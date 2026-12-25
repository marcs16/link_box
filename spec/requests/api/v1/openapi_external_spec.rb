# frozen_string_literal: true

require 'swagger_helper'

RSpec.describe 'External characters documentation', type: :request, openapi_spec: 'v1/swagger.yaml' do
  path '/api/v1/external/characters' do
    get 'Search fictional characters' do
      tags 'External discovery'
      produces 'application/json'
      parameter name: :name, in: :query, required: false, schema: { type: :string, example: 'Rick' }
      parameter name: :page, in: :query, required: false, schema: { type: :integer, example: 1 }
      response '200', 'characters returned' do
        schema '$ref' => '#/components/schemas/characters_response'
        let(:name) { 'Rick' }
        let(:page) { 1 }
        before do
          client = instance_double(RickAndMorty::Client)
          allow(RickAndMorty::Client).to receive(:new).and_return(client)
          allow(client).to receive(:characters).with(name: 'Rick', page: '1').and_return(
            'info' => { 'count' => 1, 'pages' => 1, 'next' => nil, 'prev' => nil },
            'results' => [{ 'id' => '1', 'name' => 'Rick Sanchez' }]
          )
        end
        run_test! do |response|
          expect(response.parsed_body.dig('data', 0, 'name')).to eq('Rick Sanchez')
        end
      end
    end
  end

  path '/api/v1/external/characters/{id}/import' do
    post 'Import a character as a bookmark' do
      tags 'External discovery'
      produces 'application/json'
      parameter name: :id, in: :path, required: true, schema: { type: :integer }
      parameter name: :folder_id, in: :query, required: false, schema: { type: :integer }
      response '201', 'character imported' do
        schema '$ref' => '#/components/schemas/bookmark_response'
        let(:id) { 1 }
        before do
          importer = instance_double(RickAndMorty::CharacterImporter)
          allow(RickAndMorty::CharacterImporter).to receive(:new).and_return(importer)
          allow(importer).to receive(:call).with(id: '1', folder_id: nil).and_return(
            create(:bookmark, title: 'Rick Sanchez')
          )
        end
        run_test! do |response|
          expect(response.parsed_body.dig('data', 'title')).to eq('Rick Sanchez')
        end
      end
    end
  end
end
