# frozen_string_literal: true

require "net/http"

module E621OpenAPI
  # The spec this client was generated from.
  SPEC_URL = "https://raw.githubusercontent.com/DonovanDMC/E621OpenAPI/#{SPEC_COMMIT}/openapi.yaml"

  # The spec this client was generated from, with every `$ref` inlined.
  DEREFERENCED_SPEC_URL = "https://raw.githubusercontent.com/DonovanDMC/E621OpenAPI/#{SPEC_COMMIT}/openapi.dereferenced.yaml"

  # Fetches the spec this client was generated from, as YAML.
  def self.fetch_spec(dereferenced: false)
    response = Net::HTTP.get_response(URI(dereferenced ? DEREFERENCED_SPEC_URL : SPEC_URL))
    raise "Failed to fetch the spec: #{response.code} #{response.message}" unless response.is_a?(Net::HTTPSuccess)

    response.body.to_s
  end
end
