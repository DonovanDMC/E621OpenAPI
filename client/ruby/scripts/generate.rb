# frozen_string_literal: true

# Generates the operations, enums, and RBS types from ../../openapi.yaml.
# Responses are left as hashes, typed with RBS records, since most oneOfs
# have nothing to tell their branches apart at runtime.

require "fileutils"
require "json"
require "yaml"

ROOT = File.expand_path("..", __dir__)
SPEC = YAML.load_file(File.expand_path("../../openapi.yaml", ROOT))
COMPONENTS = SPEC.fetch("components")

def ref_name(ref) = ref.split("/").last

def resolve(obj, kind)
  obj.key?("$ref") ? COMPONENTS.fetch(kind).fetch(ref_name(obj["$ref"])) : obj
end

# RBS type aliases have to start lowercase
def alias_name(name)
  name.gsub("OAuth", "Oauth").gsub(/([A-Z]+)([A-Z][a-z])/, '\1_\2').gsub(/([a-z\d])([A-Z])/, '\1_\2').downcase
end

def const_name(name) = name.gsub(/([a-z\d])([A-Z])/, '\1_\2').gsub(/[^A-Za-z\d]+/, "_").upcase

def method_name(operation_id) = operation_id.tr("/#", "__")

def literal(value) = value.is_a?(String) ? JSON.generate(value) : value.inspect

def record_key(key) = key.match?(/\A[a-z_][A-Za-z\d_]*\z/) ? "#{key}:" : ":#{JSON.generate(key)} =>"

def union(types)
  types = types.uniq
  types.size == 1 ? types.first : "(#{types.join(" | ")})"
end

def optional(type) = type.end_with?("?") || type == "nil" || type == "untyped" ? type : "#{type}?"

# only description and the like, used to annotate an allOf
def annotation?(schema) = (schema.keys & %w[$ref type properties oneOf anyOf allOf enum items additionalProperties]).empty?

def merge_objects(schemas)
  schemas.map { resolve(_1, "schemas") }.each_with_object({ "type" => "object", "properties" => {}, "required" => [] }) do |s, merged|
    s = merge_objects(s["allOf"]) if s["allOf"]
    raise "can't merge #{s.keys} in allOf" unless s["type"] == "object"

    merged["properties"].merge!(s["properties"] || {})
    merged["required"] |= s["required"] || []
  end
end

def rbs_type(schema, prefix: "")
  return "untyped" if schema.nil?

  type = if schema["$ref"]
    "#{prefix}#{alias_name(ref_name(schema["$ref"]))}"
  elsif (list = schema["oneOf"] || schema["anyOf"])
    union(list.map { rbs_type(_1, prefix:) })
  elsif schema["allOf"]
    parts = schema["allOf"].reject { annotation?(_1) }
    resolved = parts.map { resolve(_1, "schemas") }
    # used to add values to an enum
    if parts.size > 1 && resolved.all? { _1["enum"] }
      union(resolved.flat_map { _1["enum"] }.map { literal(_1) })
    elsif parts.size == 1
      rbs_type(parts.first, prefix:)
    else
      rbs_type(merge_objects(parts), prefix:)
    end
  elsif schema["enum"]
    union(schema["enum"].map { literal(_1) })
  else
    case schema["type"]
    when "string" then schema["format"] == "binary" ? "(::IO | ::StringIO)" : "String"
    when "integer" then "Integer"
    when "number" then "Numeric"
    when "boolean" then "bool"
    when "array" then "Array[#{rbs_type(schema["items"], prefix:)}]"
    when "object", nil then object_type(schema, prefix:)
    else raise "unknown type #{schema["type"].inspect}"
    end
  end
  schema["nullable"] ? optional(type) : type
end

def object_type(schema, prefix:)
  props = schema["properties"] || {}
  if props.empty?
    extra = schema["additionalProperties"]
    return "Hash[Symbol, #{extra.is_a?(Hash) ? rbs_type(extra, prefix:) : "untyped"}]"
  end

  required = schema["required"] || []
  fields = props.map do |key, value|
    "#{"?" unless required.include?(key)}#{record_key(key)} #{rbs_type(value, prefix:)}"
  end
  "{ #{fields.join(", ")} }"
end

# Params like `search[id]` and `pool[post_ids][]` become nested keyword arguments.
Param = Struct.new(:path, :schema, :required, :description)

def param_tree(params)
  tree = {}
  params.each do |param|
    *parents, last = param.path
    node = parents.reduce(tree) { |t, key| (t[key] ||= { children: {}, required: false })[:children] }
    node[last] = { param: }
    parents.reduce(tree) { |t, key| t[key].tap { _1[:required] ||= param.required }[:children] }
  end
  tree
end

def tree_type(node)
  return param_type(node[:param]) if node[:param]

  fields = node[:children].map { |key, child| "#{"?" unless child_required?(child)}#{record_key(key)} #{tree_type(child)}" }
  "{ #{fields.join(", ")} }"
end

def child_required?(node) = node[:param] ? node[:param].required : node[:required]

def param_type(param)
  # the spec types page as a string so it can take `a<id>`/`b<id>`
  return "Integer | String" if param.path == ["page"]

  rbs_type(param.schema, prefix: "Types::")
end

def split_name(name)
  raise "can't parse param #{name}" unless name.match?(/\A\w+(\[\w+\])*(\[\])?\z/)

  [name.delete_suffix("[]").scan(/\w+/), name.end_with?("[]")]
end

def build_param(name, schema, required, description)
  parts, array = split_name(name)
  schema = { "type" => "array", "items" => schema } if array && schema["type"] != "array"
  Param.new(parts, schema, required, description)
end

Operation = Struct.new(:id, :method, :http_method, :path, :summary, :description, :path_params, :query, :body, :body_type, :response)

SUCCESS = /\A[23]\d\d\z/

def response_type(op)
  types = op["responses"].select { |code, _| code.match?(SUCCESS) }.map do |_, response|
    content = resolve(response, "responses")["content"]
    if content.nil? then "nil"
    elsif content["application/json"] then rbs_type(content["application/json"]["schema"], prefix: "Types::")
    elsif content["text/plain"] then "String"
    else raise "#{op["operationId"]}: unknown response type #{content.keys}"
    end
  end
  raise "#{op["operationId"]}: no success response" if types.empty?

  union(types)
end

def operations
  SPEC.fetch("paths").flat_map do |path, item|
    item.map do |http_method, op|
      params = (op["parameters"] || []).map { resolve(_1, "parameters") }
      path_params = params.select { _1["in"] == "path" }
      raise "#{op["operationId"]}: path params out of order" unless path.scan(/\{(\w+)\}/).flatten == path_params.map { _1["name"] }

      query = params.select { _1["in"] == "query" }.map { build_param(_1["name"], _1["schema"], _1["required"], _1["description"]) }
      raise "#{op["operationId"]}: unknown param location" unless params.all? { %w[path query].include?(_1["in"]) }

      body = []
      body_type = nil
      if op["requestBody"]
        content = resolve(op["requestBody"], "requestBodies")["content"]
        body_type, media = content.first
        schema = resolve(media["schema"], "schemas")
        body = schema.fetch("properties").map { |name, s| build_param(name, s, (schema["required"] || []).include?(name), s["description"]) }
      end

      Operation.new(op["operationId"], method_name(op["operationId"]), http_method, path, op["summary"], op["description"],
                    path_params, query, body, body_type, response_type(op))
    end
  end
end

def comment(text, indent)
  text.to_s.strip.lines.map { |line| "#{indent}##{" " unless line.strip.empty?}#{line.rstrip}".rstrip }.join("\n")
end

def doc(op, indent)
  [comment(op.summary, indent), op.description && comment(op.description, indent)].compact.join("\n#{indent}#\n")
end

# Ruby keywords can be keyword arguments, but not plain local variables
KEYWORDS = %w[alias and begin break case class def defined? do else elsif end ensure false for if in module next nil not or redo rescue retry return self super then true undef unless until when while yield __method__].freeze

def local(name) = KEYWORDS.include?(name) ? "binding.local_variable_get(:#{name})" : name

def top_level(params) = param_tree(params)

def ruby_method(op)
  query = top_level(op.query)
  body = top_level(op.body)
  dupes = query.keys & body.keys
  raise "#{op.id}: #{dupes} is in the query and body" unless dupes.empty?

  positional = op.path_params.map { _1["name"].gsub(/([a-z])([A-Z])/, '\1_\2').downcase }
  kwargs = query.merge(body).map { |key, node| child_required?(node) ? "#{key}:" : "#{key}: nil" }
  args = (positional + kwargs).join(", ")
  path = op.path.gsub(/\{\w+\}/).with_index { |_, i| "\#{escape(#{positional[i]})}" }

  call = ["request(:#{op.http_method}, \"#{path}\""]
  call << "query: { #{query.keys.map { "#{_1}: #{local(_1)}" }.join(", ")} }" unless query.empty?
  call << "body: { #{body.keys.map { "#{_1}: #{local(_1)}" }.join(", ")} }" unless body.empty?
  call << "body_type: #{op.body_type.inspect}" if op.body_type
  <<~RUBY.gsub(/^/, "    ").gsub(/^\s+$/, "")
    #{doc(op, "")}
    def #{op.method}(#{args})
      #{call.join(", ")})
    end
  RUBY
end

def rbs_method(op)
  positional = op.path_params.map { |p| "#{rbs_type(p["schema"], prefix: "Types::")} #{p["name"].gsub(/([a-z])([A-Z])/, '\1_\2').downcase}" }
  kwargs = top_level(op.query).merge(top_level(op.body)).map do |key, node|
    "#{"?" unless child_required?(node)}#{key}: #{tree_type(node)}"
  end
  <<~RBS.gsub(/^/, "    ").gsub(/^\s+$/, "")
    #{doc(op, "")}
    def #{op.method}: (#{(positional + kwargs).join(", ")}) -> #{op.response}
  RBS
end

HEADER = "# Generated by scripts/generate.rb from the E621OpenAPI spec, don't edit by hand.\n"

def write(path, content)
  full = File.join(ROOT, path)
  FileUtils.mkdir_p(File.dirname(full))
  File.write(full, content)
  puts "Wrote #{path}"
end

ops = operations
dupes = ops.map(&:method).tally.select { |_, n| n > 1 }
raise "duplicate method names: #{dupes.keys}" unless dupes.empty?

write "lib/e621_openapi/operations.rb", <<~RUBY
  #{HEADER}
  module E621OpenAPI
    # One method per operation in the spec, named after its operationId.
    module Operations
  #{ops.map { ruby_method(_1) }.join("\n")}  end
  end
RUBY

write "sig/e621_openapi/operations.rbs", <<~RBS
  #{HEADER}
  module E621OpenAPI
    module Operations
  #{ops.map { rbs_method(_1) }.join("\n")}  end
  end
RBS

schemas = COMPONENTS.fetch("schemas")
write "sig/e621_openapi/types.rbs", <<~RBS
  #{HEADER}
  module E621OpenAPI
    module Types
  #{schemas.map { |name, schema| [schema["description"] && comment(schema["description"], "    "), "    type #{alias_name(name)} = #{rbs_type(schema)}"].compact.join("\n") }.join("\n\n")}
    end
  end
RBS

enums = schemas.select { |_, s| s["x-enum-varnames"] }.map do |name, schema|
  values = schema.fetch("enum")
  varnames = schema["x-enum-varnames"]
  raise "#{name}: x-enum-varnames has #{varnames.size} names for #{values.size} enum values" unless values.size == varnames.size

  [name, varnames.zip(values)]
end

write "lib/e621_openapi/enums.rb", <<~RUBY
  #{HEADER}
  module E621OpenAPI
  #{enums.map { |name, members| "  module #{name}\n#{members.map { |n, v| "    #{const_name(n)} = #{literal(v)}" }.join("\n")}\n  end" }.join("\n\n")}
  end
RUBY

write "sig/e621_openapi/enums.rbs", <<~RBS
  #{HEADER}
  module E621OpenAPI
  #{enums.map { |name, members| "  module #{name}\n#{members.map { |n, v| "    #{const_name(n)}: #{literal(v)}" }.join("\n")}\n  end" }.join("\n\n")}
  end
RBS

sha = `git -C #{ROOT} rev-parse HEAD`.strip
raise "couldn't get the commit" unless $?.success?

write "lib/e621_openapi/spec_commit.rb", <<~RUBY
  #{HEADER}
  module E621OpenAPI
    # The E621OpenAPI commit this client was generated from.
    SPEC_COMMIT = "#{sha}"
  end
RUBY

puts "Generated #{ops.size} operations, #{schemas.size} types, and #{enums.size} enums"
