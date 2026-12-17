# frozen_string_literal: true

require 'rails_helper'

RSpec.describe External::GraphqlClient do
  subject(:client) do
    described_class.new(
      endpoint: 'https://example.test/graphql',
      open_timeout: 2,
      read_timeout: 4
    )
  end

  describe '#execute' do
    it 'posts a GraphQL request through HTTParty' do
      response = instance_double(
        HTTParty::Response,
        code: 200,
        body: JSON.generate('data' => { 'viewer' => { 'id' => '1' } })
      )

      expect(HTTParty).to receive(:post).with(
        'https://example.test/graphql',
        headers: {
          'Content-Type' => 'application/json',
          'Accept' => 'application/json'
        },
        body: JSON.generate(query: 'query Viewer { viewer { id } }', variables: { page: 1 }),
        open_timeout: 2,
        read_timeout: 4
      ).and_return(response)

      result = client.execute(
        query: 'query Viewer { viewer { id } }',
        variables: { page: 1 }
      )

      expect(result).to eq('viewer' => { 'id' => '1' })
    end

    it 'normalizes non-success HTTP responses' do
      response = instance_double(HTTParty::Response, code: 503, body: '{}')
      allow(HTTParty).to receive(:post).and_return(response)

      expect do
        client.execute(query: 'query { health }')
      end.to raise_error(ExternalServiceError) { |error|
        expect(error.code).to eq('external_http_error')
        expect(error.details).to eq(status: 503)
      }
    end

    it 'normalizes GraphQL errors returned with a successful HTTP status' do
      errors = [{ 'message' => 'Something went wrong' }]
      response = instance_double(
        HTTParty::Response,
        code: 200,
        body: JSON.generate('errors' => errors)
      )
      allow(HTTParty).to receive(:post).and_return(response)

      expect do
        client.execute(query: 'query { broken }')
      end.to raise_error(ExternalServiceError) { |error|
        expect(error.code).to eq('external_graphql_error')
        expect(error.details).to eq(errors)
      }
    end

    it 'normalizes invalid JSON responses' do
      response = instance_double(
        HTTParty::Response,
        code: 200,
        body: '<html>not json</html>'
      )
      allow(HTTParty).to receive(:post).and_return(response)

      expect do
        client.execute(query: 'query { health }')
      end.to raise_error(ExternalServiceError) { |error|
        expect(error.code).to eq('invalid_external_response')
      }
    end

    it 'normalizes network timeouts' do
      allow(HTTParty).to receive(:post).and_raise(Net::ReadTimeout)

      expect do
        client.execute(query: 'query { health }')
      end.to raise_error(ExternalServiceError) { |error|
        expect(error.code).to eq('external_service_unavailable')
      }
    end
  end
end
