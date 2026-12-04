# frozen_string_literal: true

require_relative "lib/e621_openapi/version"

Gem::Specification.new do |spec|
  spec.name = "e621_openapi"
  spec.version = E621OpenAPI::VERSION
  spec.authors = ["Donovan_DMC"]
  spec.email = ["hewwo@yiff.rocks"]
  spec.summary = "RBS types and a client for the e621.net API, generated from the E621OpenAPI spec."
  spec.homepage = "https://e621.wiki"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.2"

  spec.metadata = {
    "source_code_uri" => "https://github.com/DonovanDMC/E621OpenAPI/tree/master/client/ruby",
    "bug_tracker_uri" => "https://github.com/DonovanDMC/E621OpenAPI/issues",
    "rubygems_mfa_required" => "true"
  }

  spec.files = Dir["lib/**/*.rb", "sig/**/*.rbs", "README.md"]
  spec.require_paths = ["lib"]
end
