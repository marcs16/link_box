# frozen_string_literal: true

require 'httparty'

module External
  class GraphqlClient
    DEFAULT_OPEN_TIMEOUT = 3
    DEFAULT_READ_TIMEOUT = 5

    def initialize(endpoint:, open_timeout: DEFAULT_OPEN_TIMEOUT, read_timeout: DEFAULT_READ_TIMEOUT)
      @endpoint = endpoint
      @open_timeout = open_timeout
      @read_timeout = read_timeout
    end

    def execute(query:, variables: {})
      response = HTTParty.post(
        endpoint,
        headers: headers,
        body: JSON.generate(query:, variables:),
        open_timeout:,
        read_timeout:
      )

      unless response.code.between?(200, 299)
        raise ExternalServiceError.new(
          'External GraphQL request failed',
          code: 'external_http_error',
          details: { status: response.code }
        )
      end

      payload = JSON.parse(response.body)

      if payload['errors'].present?
        raise ExternalServiceError.new(
          'External GraphQL response contains errors',
          code: 'external_graphql_error',
          details: payload['errors']
        )
      end

      payload.fetch('data')
    rescue JSON::ParserError => e
      raise ExternalServiceError.new(
        'External service returned invalid JSON',
        code: 'invalid_external_response',
        details: e.message
      )
    rescue Timeout::Error, SocketError, Errno::ECONNREFUSED => e
      raise ExternalServiceError.new(
        'External service is unavailable',
        code: 'external_service_unavailable',
        details: e.class.name
      )
    end

    private

    attr_reader :endpoint, :open_timeout, :read_timeout

    def headers
      {
        'Content-Type' => 'application/json',
        'Accept' => 'application/json'
      }
    end
  end
end
