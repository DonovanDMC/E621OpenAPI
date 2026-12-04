# frozen_string_literal: true

require "minitest/autorun"
require "stringio"
require "webmock/minitest"
require_relative "../lib/e621_openapi"

class ClientTest < Minitest::Test
  USER_AGENT = "E621OpenAPI Tests"

  def setup
    @client = E621OpenAPI::Client.new(user_agent: USER_AGENT)
  end

  def json(body, status: 200) = { status:, body: JSON.generate(body), headers: { "Content-Type" => "application/json" } }

  def test_query_params
    stub_request(:get, "https://e621.net/posts.json?limit=2&tags=fox").to_return(json([{ id: 1 }]))
    assert_equal [{ id: 1 }], @client.posts_index(tags: "fox", limit: 2)
  end

  def test_headers
    stub_request(:get, "https://e621.net/posts/1.json")
      .with(headers: { "User-Agent" => USER_AGENT, "Accept" => "application/json" })
      .to_return(json({ id: 1 }))
    @client.posts_show(1)
  end

  def test_basic_auth
    client = E621OpenAPI::Client.new(user_agent: USER_AGENT, username: "user", api_key: "key")
    stub_request(:get, "https://e621.net/posts/1.json").with(basic_auth: %w[user key]).to_return(json({ id: 1 }))
    client.posts_show(1)
  end

  def test_set_credentials
    stub_request(:get, "https://e621.net/posts/1.json").with(basic_auth: %w[user key]).to_return(json({ id: 1 }))
    @client.set_credentials("user", "key").posts_show(1)
    assert @client.credentials?
    assert_equal "user", @client.username
    refute_includes @client.inspect, "key"
  end

  def test_clear_credentials
    client = E621OpenAPI::Client.new(user_agent: USER_AGENT, bearer_token: "token")
    stub_request(:get, "https://e621.net/posts/1.json").to_return(json({ id: 1 }))
    client.clear_credentials.posts_show(1)
    assert_requested(:get, "https://e621.net/posts/1.json") { _1.headers["Authorization"].nil? }
    refute client.credentials?
  end

  def test_bearer_token
    client = E621OpenAPI::Client.new(user_agent: USER_AGENT, bearer_token: "token")
    stub_request(:get, "https://e621.net/posts/1.json").with(headers: { "Authorization" => "Bearer token" }).to_return(json({ id: 1 }))
    client.posts_show(1)
    assert client.credentials?
  end

  def test_set_bearer_token_replaces_credentials
    client = E621OpenAPI::Client.new(user_agent: USER_AGENT, username: "user", api_key: "key")
    stub_request(:get, "https://e621.net/posts/1.json").with(headers: { "Authorization" => "Bearer token" }).to_return(json({ id: 1 }))
    client.set_bearer_token("token").posts_show(1)
    assert_nil client.username
  end

  def test_set_credentials_replaces_bearer_token
    client = E621OpenAPI::Client.new(user_agent: USER_AGENT, bearer_token: "token")
    stub_request(:get, "https://e621.net/posts/1.json").with(basic_auth: %w[user key]).to_return(json({ id: 1 }))
    client.set_credentials("user", "key").posts_show(1)
  end

  def test_auth_is_one_or_the_other
    assert_raises(ArgumentError) { E621OpenAPI::Client.new(user_agent: USER_AGENT, username: "user", api_key: "key", bearer_token: "token") }
  end

  def test_auth_needs_both
    assert_raises(ArgumentError) { E621OpenAPI::Client.new(user_agent: USER_AGENT, username: "user") }
  end

  def test_nested_query_params
    stub_request(:get, "https://e621.net/appeals.json")
      .with(query: { "search[id]" => "1,2", "search[status]" => "pending" })
      .to_return(json([]))
    @client.appeals_index(search: { id: "1,2", status: "pending" })
  end

  def test_path_params_are_escaped
    stub_request(:get, "https://e621.net/users/a%20b%2Fc.json").to_return(json({ id: 1 }))
    @client.users_show("a b/c")
  end

  def test_form_body
    stub_request(:post, "https://e621.net/pools.json")
      .with(
        body: "pool%5Bname%5D=test&pool%5Bis_active%5D=true&pool%5Bpost_ids%5D%5B%5D=1&pool%5Bpost_ids%5D%5B%5D=2",
        headers: { "Content-Type" => "application/x-www-form-urlencoded" }
      )
      .to_return(json({ id: 1 }))
    @client.pools_create(pool: { name: "test", description: nil, is_active: true, post_ids: [1, 2] })
  end

  def test_multipart_body
    stub_request(:post, "https://e621.net/uploads.json").with do |req|
      body = req.body.b
      req.headers["Content-Type"].start_with?("multipart/form-data; boundary=") &&
        body.include?(%(name="upload[tag_string]"\r\n\r\nfox)) &&
        body.include?(%(name="upload[file]"; filename="fox.png")) &&
        body.include?("\x89PNG\xFF".b) &&
        body.include?(%(name="upload[source]"\r\n\r\nhttps://example.com/ü).b)
    end.to_return(json({ success: true, location: "/posts/1", post_id: 1, upload_id: 1 }))

    file = StringIO.new("\x89PNG\xFF".b)
    def file.path = "/tmp/fox.png"
    @client.uploads_create(upload: { file:, tag_string: "fox", rating: "s", source: "https://example.com/ü" })
  end

  def test_empty_response
    stub_request(:delete, "https://e621.net/api_keys/1.json").to_return(status: 204)
    assert_nil @client.api_keys_destroy(1)
  end

  def test_redirect_is_success
    stub_request(:post, "https://e621.net/blips/1/delete.json").to_return(status: 302, headers: { "Location" => "/blips/1" })
    assert_nil @client.blips_delete(1)
  end

  def test_error
    stub_request(:get, "https://e621.net/posts/1.json").to_return(json({ success: false, reason: "not found" }, status: 404))
    error = assert_raises(E621OpenAPI::Error) { @client.posts_show(1) }
    assert_equal 404, error.status
    assert_equal({ success: false, reason: "not found" }, error.body)
    assert_equal "GET /posts/1.json failed with 404: not found", error.message
  end

  def test_text_response
    stub_request(:get, "https://e621.net/health").to_return(status: 200, body: "OK", headers: { "Content-Type" => "text/plain" })
    assert_equal "OK", @client.health_index
  end

  def test_base_url
    client = E621OpenAPI::Client.new(user_agent: USER_AGENT, base_url: "https://e926.net")
    stub_request(:get, "https://e926.net/posts/1.json").to_return(json({ id: 1 }))
    client.posts_show(1)
  end

  def test_enum
    assert_equal 1, E621OpenAPI::TagCategory::ARTIST
  end
end
