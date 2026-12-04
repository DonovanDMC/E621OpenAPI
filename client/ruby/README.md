# e621_openapi

RBS types and a client for the [e621.net](https://e621.net) API, generated from the [E621OpenAPI](https://github.com/DonovanDMC/E621OpenAPI) spec. A new version is published every time the spec is updated.

<!-- spec-commit -->

Generated from the latest version of the spec.

<!-- /spec-commit -->

```ruby
require "e621_openapi"

client = E621OpenAPI::Client.new(
  user_agent: "MyProject/1.0 (by username on e621)",
  # optional, see https://e621.wiki/authentication/
  username: "username",
  api_key: "api_key"
  # or an OAuth access token with the full scope
  # bearer_token: "token"
)

posts = client.posts_index(tags: "fox", limit: 10)
client.uploads_create(upload: { file: File.open("fox.png", "rb"), tag_string: "fox", rating: "s" })
```

Credentials can also be changed later with `client.set_credentials("username", "api_key")` or `client.set_bearer_token("token")`, which replace each other, and removed with `client.clear_credentials`.

There's a method for each operation, named after its operationId (`posts#index` is `posts_index`). Path parameters are positional, and everything else is a keyword argument. Bracketed parameters are nested hashes, so `search[name_matches]` is `search: { name_matches: "..." }`, and arrays like `pool[post_ids][]` take an `Array`. Pass `base_url: "https://e926.net"` to use e926.

Responses are returned as hashes with symbol keys. Empty responses and redirects return `nil`, and anything else that isn't a 2xx raises `E621OpenAPI::Error`, which has the `status`, the parsed `body`, and the `request` and `response`.

## Types

Every operation and schema has an [RBS](https://github.com/ruby/rbs) signature, with the schemas as record types under `E621OpenAPI::Types`, like `E621OpenAPI::Types::basic_post`. They're in the gem's `sig` directory, so [Steep](https://github.com/soutaro/steep) picks them up with `library "e621_openapi"` in your Steepfile.

Some responses are a union of the formats they can return, like `posts_show`, which depends on `mode` and `v1`. Check the shape (`post.key?(:post)`) or use a type annotation to narrow them.

## Spec

The commit the gem was generated from is `E621OpenAPI::SPEC_COMMIT`, and `E621OpenAPI.fetch_spec` returns the spec at that commit as YAML. Pass `dereferenced: true` for the version with every `$ref` inlined. The URLs are `E621OpenAPI::SPEC_URL` and `E621OpenAPI::DEREFERENCED_SPEC_URL`.

Issues with endpoints, parameters, or response types should be reported to [E621OpenAPI](https://github.com/DonovanDMC/E621OpenAPI/issues).
