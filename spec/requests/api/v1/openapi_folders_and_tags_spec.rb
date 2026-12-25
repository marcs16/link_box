# frozen_string_literal: true

require 'swagger_helper'

RSpec.describe 'Folders and tags documentation', type: :request, openapi_spec: 'v1/swagger.yaml' do
  path '/api/v1/folders' do
    get 'List folders' do
      tags 'Folders'
      produces 'application/json'
      response '200', 'folders listed' do
        schema '$ref' => '#/components/schemas/named_collection'
        before { create(:folder, name: 'Ruby') }
        run_test! do |response|
          expect(response.parsed_body.fetch('data').first.fetch('name')).to eq('Ruby')
        end
      end
    end

    post 'Create a folder' do
      tags 'Folders'
      consumes 'application/json'
      produces 'application/json'
      parameter name: :payload, in: :body, required: true, schema: {
        type: :object, required: ['folder'], properties: {
          folder: { type: :object, required: ['name'], properties: { name: { type: :string, example: 'Ruby' } } }
        }
      }
      response '201', 'folder created' do
        schema '$ref' => '#/components/schemas/named_response'
        let(:payload) { { folder: { name: 'Ruby' } } }
        run_test! do |response|
          expect(response.parsed_body.dig('data', 'name')).to eq('Ruby')
        end
      end
    end
  end

  path '/api/v1/folders/{id}' do
    parameter name: :id, in: :path, required: true, schema: { type: :integer }

    patch 'Update a folder' do
      tags 'Folders'
      consumes 'application/json'
      produces 'application/json'
      parameter name: :payload, in: :body, required: true, schema: {
        type: :object, properties: {
          folder: { type: :object, properties: { name: { type: :string, example: 'Rails' } } }
        }
      }
      response '200', 'folder updated' do
        schema '$ref' => '#/components/schemas/named_response'
        let(:id) { create(:folder).id }
        let(:payload) { { folder: { name: 'Rails' } } }
        run_test! do |response|
          expect(response.parsed_body.dig('data', 'name')).to eq('Rails')
        end
      end
    end

    delete 'Delete a folder' do
      tags 'Folders'
      response '204', 'folder deleted' do
        let(:id) { create(:folder).id }
        run_test!
      end
    end
  end

  path '/api/v1/tags' do
    get 'List tags' do
      tags 'Tags'
      produces 'application/json'
      response '200', 'tags listed' do
        schema '$ref' => '#/components/schemas/named_collection'
        before { create(:tag, name: 'Ruby') }
        run_test! do |response|
          expect(response.parsed_body.fetch('data').first.fetch('name')).to eq('Ruby')
        end
      end
    end

    post 'Create a tag' do
      tags 'Tags'
      consumes 'application/json'
      produces 'application/json'
      parameter name: :payload, in: :body, required: true, schema: {
        type: :object, required: ['tag'], properties: {
          tag: { type: :object, required: ['name'], properties: { name: { type: :string, example: 'Ruby' } } }
        }
      }
      response '201', 'tag created' do
        schema '$ref' => '#/components/schemas/named_response'
        let(:payload) { { tag: { name: 'Ruby' } } }
        run_test! do |response|
          expect(response.parsed_body.dig('data', 'name')).to eq('Ruby')
        end
      end
    end
  end

  path '/api/v1/tags/{id}' do
    parameter name: :id, in: :path, required: true, schema: { type: :integer }

    patch 'Update a tag' do
      tags 'Tags'
      consumes 'application/json'
      produces 'application/json'
      parameter name: :payload, in: :body, required: true, schema: {
        type: :object, properties: {
          tag: { type: :object, properties: { name: { type: :string, example: 'Rails' } } }
        }
      }
      response '200', 'tag updated' do
        schema '$ref' => '#/components/schemas/named_response'
        let(:id) { create(:tag).id }
        let(:payload) { { tag: { name: 'Rails' } } }
        run_test! do |response|
          expect(response.parsed_body.dig('data', 'name')).to eq('Rails')
        end
      end
    end

    delete 'Delete a tag' do
      tags 'Tags'
      response '204', 'tag deleted' do
        let(:id) { create(:tag).id }
        run_test!
      end
    end
  end
end
