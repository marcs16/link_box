# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'External characters API', type: :request do
  describe 'GET /api/v1/external/characters' do
    it 'returns normalized character search results' do
      client = instance_double(RickAndMorty::Client)

      allow(RickAndMorty::Client).to receive(:new).and_return(client)
      allow(client).to receive(:characters).with(name: 'Rick', page: '1').and_return(
        {
          'info' => { 'count' => 1, 'pages' => 1, 'next' => nil, 'prev' => nil },
          'results' => [{ 'id' => '1', 'name' => 'Rick Sanchez' }]
        }
      )

      get '/api/v1/external/characters', params: { name: 'Rick', page: 1 }

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body.dig('data', 0, 'name')).to eq('Rick Sanchez')
    end
  end

  describe 'POST /api/v1/external/characters/:id/import' do
    it 'imports a fictional character as a bookmark' do
      importer = instance_double(RickAndMorty::CharacterImporter)
      bookmark = create(:bookmark, title: 'Rick Sanchez')

      allow(RickAndMorty::CharacterImporter).to receive(:new).and_return(importer)
      allow(importer).to receive(:call).with(id: '1', folder_id: nil).and_return(bookmark)

      post '/api/v1/external/characters/1/import'

      expect(response).to have_http_status(:created)
      expect(response.parsed_body.dig('data', 'title')).to eq('Rick Sanchez')
    end
  end
end
