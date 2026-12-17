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
      response = perform_request(query, variables)
      validate_http_response!(response)

      payload = parse_response(response)
      validate_graphql_response!(payload)

      payload.fetch('data')
    rescue JSON::ParserError => e
      raise invalid_response_error(e)
    rescue Timeout::Error, SocketError, Errno::ECONNREFUSED => e
      raise unavailable_error(e)
    end

    private

    attr_reader :endpoint, :open_timeout, :read_timeout

    def perform_request(query, variables)
      HTTParty.post(
        endpoint,
        headers:,
        body: JSON.generate(query:, variables:),
        open_timeout:,
        read_timeout:
      )
    end

    def validate_http_response!(response)
      return if response.code.between?(200, 299)

      raise ExternalServiceError.new(
        'External GraphQL request failed',
        code: 'external_http_error',
        details: { status: response.code }
      )
    end

    def parse_response(response)
      JSON.parse(response.body)
    end

    def validate_graphql_response!(payload)
      return if payload['errors'].blank?

      raise ExternalServiceError.new(
        'External GraphQL response contains errors',
        code: 'external_graphql_error',
        details: payload['errors']
      )
    end

    def invalid_response_error(error)
      ExternalServiceError.new(
        'External service returned invalid JSON',
        code: 'invalid_external_response',
        details: error.message
      )
    end

    def unavailable_error(error)
      ExternalServiceError.new(
        'External service is unavailable',
        code: 'external_service_unavailable',
        details: error.class.name
      )
    end

    def headers
      {
        'Content-Type' => 'application/json',
        'Accept' => 'application/json'
      }
    end
  end
end
