# frozen_string_literal: true

require 'net/http'

module External
  class GraphqlClient
    DEFAULT_OPEN_TIMEOUT = 3
    DEFAULT_READ_TIMEOUT = 5

    def initialize(endpoint:, open_timeout: DEFAULT_OPEN_TIMEOUT, read_timeout: DEFAULT_READ_TIMEOUT)
      @endpoint = URI(endpoint)
      @open_timeout = open_timeout
      @read_timeout = read_timeout
    end

    def execute(query:, variables: {})
      response = http.request(build_request(query, variables))

      unless response.is_a?(Net::HTTPSuccess)
        raise ExternalServiceError.new(
          'External GraphQL request failed',
          code: 'external_http_error',
          details: { status: response.code.to_i }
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

    def http
      Net::HTTP.new(endpoint.host, endpoint.port).tap do |client|
        client.use_ssl = endpoint.scheme == 'https'
        client.open_timeout = open_timeout
        client.read_timeout = read_timeout
      end
    end

    def build_request(query, variables)
      Net::HTTP::Post.new(endpoint).tap do |request|
        request['Content-Type'] = 'application/json'
        request['Accept'] = 'application/json'
        request.body = JSON.generate(query:, variables:)
      end
    end
  end
end
