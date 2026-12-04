# frozen_string_literal: true

# Not run, only type checked by steep to make sure the signatures are usable.

client = E621OpenAPI::Client.new(user_agent: "MyProject/1.0 (by username on e621)")

post = client.posts_show(1, mode: "basic")
if post.is_a?(Hash) && !post.key?(:post)
  id = post[:id]
  # @type var id: Integer
  puts id
end

client.appeals_index(search: { status: "pending_claimed" }).each do |appeal|
  # @type var created: String
  created = appeal[:created_at]
  puts created
end

client.uploads_create(upload: { file: File.open("fox.png"), tag_string: "fox", rating: "s" })

tag = client.tags_show(1)
puts tag[:category] == E621OpenAPI::TagCategory::ARTIST
