# frozen_string_literal: true

module E621OpenAPI
  # Raised for any response that isn't a 2xx or a documented redirect.
  class Error < StandardError
    attr_reader :request, :response, :status, :body

    def initialize(request, response, body)
      @request = request
      @response = response
      @status = response.code.to_i
      @body = body
      message = message_from(body)
      super("#{request.method} #{request.path} failed with #{@status}#{": #{message}" if message}")
    end

    private

    def message_from(body)
      return body[:message] || body[:reason] || body[:errors]&.to_s if body.is_a?(Hash)

      body unless body.to_s.empty? || body.to_s.start_with?("<")
    end
  end
end
