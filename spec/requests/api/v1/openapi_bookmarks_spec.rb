# frozen_string_literal: true

require 'swagger_helper'

RSpec.describe 'Bookmarks documentation', type: :request, openapi_spec: 'v1/swagger.yaml' do
  path '/api/v1/bookmarks' do
    get 'List and search bookmarks' do
      tags 'Bookmarks'
      produces 'application/json'
      parameter name: :q, in: :query, required: false, schema: { type: :string }, description: 'Search text'
      parameter name: :folder_id, in: :query, required: false, schema: { type: :integer }
      parameter name: :tag, in: :query, required: false, schema: { type: :string }
      parameter name: :favorite, in: :query, required: false, schema: { type: :boolean }
      parameter name: :archived, in: :query, required: false, schema: { type: :boolean }
      parameter name: :page, in: :query, required: false, schema: { type: :integer }
      parameter name: :per_page, in: :query, required: false, schema: { type: :integer }
      response '200', 'paginated bookmarks' do
        schema '$ref' => '#/components/schemas/bookmarks_response'
        before { create(:bookmark, title: 'Rails Guides') }
        run_test! do |response|
          expect(response.parsed_body.fetch('data').first.fetch('title')).to eq('Rails Guides')
          expect(response.parsed_body.fetch('meta')).to include('page', 'pages', 'count')
        end
      end
    end

    post 'Create a bookmark' do
      tags 'Bookmarks'
      consumes 'application/json'
      produces 'application/json'
      parameter name: :payload, in: :body, required: true, schema: {
        type: :object, required: ['bookmark'], properties: {
          bookmark: { type: :object, required: %w[title url], properties: {
            title: { type: :string, example: 'Rails Guides' },
            url: { type: :string, example: 'https://guides.rubyonrails.org' },
            description: { type: :string },
            folder_id: { type: :integer },
            tag_ids: { type: :array, items: { type: :integer } },
            favorite: { type: :boolean }, archived: { type: :boolean }
          } }
        }
      }
      response '201', 'bookmark created' do
        schema '$ref' => '#/components/schemas/bookmark_response'
        let(:payload) { { bookmark: { title: 'Rails Guides', url: 'https://guides.rubyonrails.org' } } }
        run_test! do |response|
          expect(response.parsed_body.dig('data', 'title')).to eq('Rails Guides')
        end
      end
      response '422', 'invalid bookmark' do
        schema '$ref' => '#/components/schemas/error_response'
        let(:payload) { { bookmark: { title: 'Rails Guides', url: 'invalid' } } }
        run_test! do |response|
          expect(response.parsed_body.dig('error', 'code')).to eq('validation_failed')
        end
      end
    end
  end

  path '/api/v1/bookmarks/{id}' do
    parameter name: :id, in: :path, required: true, schema: { type: :integer }

    get 'Show a bookmark' do
      tags 'Bookmarks'
      produces 'application/json'
      response '200', 'bookmark found' do
        schema '$ref' => '#/components/schemas/bookmark_response'
        let(:bookmark) { create(:bookmark) }
        let(:id) { bookmark.id }
        run_test! do |response|
          expect(response.parsed_body.dig('data', 'id')).to eq(bookmark.id)
        end
      end
      response '404', 'bookmark not found' do
        schema '$ref' => '#/components/schemas/error_response'
        let(:id) { 0 }
        run_test!
      end
    end

    patch 'Update a bookmark' do
      tags 'Bookmarks'
      consumes 'application/json'
      produces 'application/json'
      parameter name: :payload, in: :body, required: true, schema: {
        type: :object, properties: {
          bookmark: { type: :object, properties: {
            title: { type: :string }, url: { type: :string },
            favorite: { type: :boolean }, archived: { type: :boolean },
            folder_id: { type: :integer, nullable: true },
            tag_ids: { type: :array, items: { type: :integer } }
          } }
        }
      }
      response '200', 'bookmark updated' do
        schema '$ref' => '#/components/schemas/bookmark_response'
        let(:id) { create(:bookmark).id }
        let(:payload) { { bookmark: { favorite: true } } }
        run_test! do |response|
          expect(response.parsed_body.dig('data', 'favorite')).to be(true)
        end
      end
    end

    delete 'Delete a bookmark' do
      tags 'Bookmarks'
      response '204', 'bookmark deleted' do
        let(:id) { create(:bookmark).id }
        run_test!
      end
    end
  end

  path '/api/v1/bookmarks/bulk_update' do
    patch 'Update bookmarks with an idempotency key' do
      tags 'Bookmarks'
      consumes 'application/json'
      produces 'application/json'
      parameter name: 'Idempotency-Key', in: :header, required: true, schema: { type: :string }
      parameter name: :payload, in: :body, required: true, schema: {
        type: :object, required: ['bulk_update'], properties: {
          bulk_update: { type: :object, properties: {
            ids: { type: :array, items: { type: :integer }, example: [1, 2] },
            attributes: { type: :object, properties: {
              favorite: { type: :boolean }, archived: { type: :boolean }, folder_id: { type: :integer }
            } }
          } }
        }
      }
      response '200', 'bulk operation completed' do
        schema '$ref' => '#/components/schemas/bulk_response'
        let(:'Idempotency-Key') { 'swagger-example' }
        let(:bookmark) { create(:bookmark) }
        let(:payload) { { bulk_update: { ids: [bookmark.id], attributes: { favorite: true } } } }
        run_test! do |response|
          expect(response.parsed_body.dig('data', 'status')).to eq('completed')
          expect(bookmark.reload.favorite).to be(true)
        end
      end
    end
  end
end
