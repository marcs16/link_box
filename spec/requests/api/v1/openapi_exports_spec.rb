# frozen_string_literal: true

require 'swagger_helper'

RSpec.describe 'Exports documentation', type: :request, openapi_spec: 'v1/swagger.yaml' do
  path '/api/v1/exports' do
    post 'Request a bookmark export' do
      tags 'Exports'
      consumes 'application/json'
      produces 'application/json'
      parameter name: :payload, in: :body, required: true, schema: {
        type: :object, required: ['export'], properties: {
          export: { type: :object, required: ['format'], properties: {
            format: { type: :string, enum: %w[json csv], example: 'json' },
            filters: { type: :object, properties: {
              q: { type: :string }, folder_id: { type: :integer },
              tag: { type: :string }, favorite: { type: :boolean }, archived: { type: :boolean }
            } }
          } }
        }
      }
      response '202', 'export queued' do
        schema '$ref' => '#/components/schemas/export_response'
        let(:payload) { { export: { format: 'json', filters: { favorite: true } } } }
        run_test! do |response|
          expect(response.parsed_body.dig('data', 'status')).to eq('pending')
          expect(response.parsed_body.dig('meta', 'status_url')).to be_present
        end
      end
    end
  end

  path '/api/v1/exports/{id}' do
    get 'Show export status' do
      tags 'Exports'
      produces 'application/json'
      parameter name: :id, in: :path, required: true, schema: { type: :integer }
      response '200', 'export status' do
        schema '$ref' => '#/components/schemas/export_response'
        let(:id) { Export.create!(format: 'json', filters: {}).id }
        run_test! do |response|
          expect(response.parsed_body.dig('data', 'status')).to eq('pending')
        end
      end
    end
  end
end
