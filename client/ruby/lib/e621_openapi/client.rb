# frozen_string_literal: true

require "json"
require "net/http"
require "securerandom"
require "uri"

module E621OpenAPI
  # A client for the e621.net API, with a method for each operation.
  #
  #   client = E621OpenAPI::Client.new(user_agent: "MyProject/1.0 (by username on e621)")
  #   client.posts_index(tags: "fox", limit: 10)
  class Client
    include Operations

    DEFAULT_BASE_URL = "https://e621.net"

    REQUESTS = {
      get: Net::HTTP::Get,
      post: Net::HTTP::Post,
      put: Net::HTTP::Put,
      patch: Net::HTTP::Patch,
      delete: Net::HTTP::Delete
    }.freeze

    attr_reader :base_url, :user_agent, :username

    # +user_agent+ is required by e621, see https://e621.wiki/#section/User-Agent.
    # +username+ and +api_key+, or an OAuth +bearer_token+, are optional, see https://e621.wiki/authentication/.
    def initialize(user_agent:, username: nil, api_key: nil, bearer_token: nil, base_url: DEFAULT_BASE_URL, open_timeout: 10, read_timeout: 30)
      raise ArgumentError, "username and api_key must be given together" if username.nil? != api_key.nil?
      raise ArgumentError, "use either username and api_key, or bearer_token" if username && bearer_token

      @user_agent = user_agent
      @username = username
      @api_key = api_key
      @bearer_token = bearer_token
      @base_url = URI(base_url)
      @host = @base_url.host or raise ArgumentError, "base_url must have a host"
      @open_timeout = open_timeout
      @read_timeout = read_timeout
    end

    # Sets the username and API key used for every request after this, replacing any bearer token.
    def set_credentials(username, api_key)
      clear_credentials
      @username = username
      @api_key = api_key
      self
    end

    # Sets the OAuth access token used for every request after this, replacing any username and API key.
    # API requests need the +full+ scope.
    def set_bearer_token(token)
      clear_credentials
      @bearer_token = token
      self
    end

    # Makes requests anonymous again.
    def clear_credentials
      @username = nil
      @api_key = nil
      @bearer_token = nil
      self
    end

    def credentials? = !(@username.nil? || @api_key.nil?) || !@bearer_token.nil?

    def inspect = "#<#{self.class} base_url=#{@base_url} username=#{@username.inspect}>"

    private

    def request(method, path, query: nil, body: nil, body_type: nil)
      uri = @base_url.dup
      uri.path = path
      pairs = flatten(query)
      uri.query = URI.encode_www_form(pairs) unless pairs.empty?

      req = REQUESTS.fetch(method).new(uri)
      req["User-Agent"] = @user_agent
      req["Accept"] = "application/json"
      username, api_key, bearer_token = @username, @api_key, @bearer_token
      if bearer_token
        req["Authorization"] = "Bearer #{bearer_token}"
      elsif username && api_key
        req.basic_auth(username, api_key)
      end
      encode_body(req, body, body_type) if body_type

      response = Net::HTTP.start(@host, uri.port, use_ssl: uri.scheme == "https", open_timeout: @open_timeout, read_timeout: @read_timeout) do |http|
        http.request(req)
      end
      handle(req, response)
    end

    def encode_body(req, body, body_type)
      case body_type
      when "application/json"
        req["Content-Type"] = body_type
        req.body = JSON.generate(compact(body))
      when "multipart/form-data"
        boundary = "E621OpenAPI#{SecureRandom.hex(16)}"
        req.content_type = "#{body_type}; boundary=#{boundary}"
        req.body = multipart(flatten(body), boundary)
      else
        req.content_type = body_type
        req.body = URI.encode_www_form(flatten(body))
      end
    end

    def handle(req, response)
      body = parse(response)
      case response
      when Net::HTTPSuccess then body
      # the spec only lists redirects for actions that succeeded
      when Net::HTTPRedirection then nil
      else raise Error.new(req, response, body)
      end
    end

    # built as binary, so files with non UTF-8 bytes can be joined with the rest
    def multipart(pairs, boundary)
      body = String.new(encoding: Encoding::BINARY)
      pairs.each do |name, value|
        body << "--#{boundary}\r\nContent-Disposition: form-data; name=\"#{name}\""
        if file?(value)
          body << "; filename=\"#{filename(value)}\"\r\nContent-Type: application/octet-stream\r\n\r\n" << value.read.to_s.b
        else
          body << "\r\n\r\n" << value.to_s.b
        end
        body << "\r\n"
      end
      body << "--#{boundary}--\r\n"
    end

    def parse(response)
      text = response.body
      return nil if text.nil? || text.empty?
      return text unless response.content_type == "application/json"

      JSON.parse(text, symbolize_names: true)
    end

    # { search: { id: 1 }, post_ids: [1, 2] } => [["search[id]", "1"], ["post_ids[]", "1"], ["post_ids[]", "2"]]
    def flatten(params, prefix = nil, pairs = [])
      params&.each do |key, value|
        name = prefix ? "#{prefix}[#{key}]" : key.to_s
        case value
        when nil then next
        when Hash then flatten(value, name, pairs)
        when Array then value.each { pairs << ["#{name}[]", param_value(_1)] }
        else pairs << [name, param_value(value)]
        end
      end
      pairs
    end

    def param_value(value) = file?(value) ? value : value.to_s

    def compact(value)
      case value
      when Hash then value.filter_map { |k, v| [k, compact(v)] unless v.nil? }.to_h
      when Array then value.map { compact(_1) }
      else value
      end
    end

    def file?(value) = value.respond_to?(:read)

    # quotes would end the header
    def filename(io) = (io.respond_to?(:path) && io.path ? File.basename(io.path) : "file").delete("\"\r\n")

    def escape(value) = URI.encode_www_form_component(value.to_s).gsub("+", "%20")
  end
end
