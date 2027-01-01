# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Offline character discovery', type: :request do
  before do
    allow(ENV).to receive(:[]).and_call_original
    allow(ENV).to receive(:[]).with('LINK_BOX_OFFLINE_GRAPHQL').and_return('1')
    Rails.cache.clear
    expect(HTTParty).not_to receive(:post)
  end

  it 'filters local sample characters without an external request' do
    get '/api/v1/external/characters', params: { name: 'Vale', page: 1 }

    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.fetch('data').pluck('name')).to contain_exactly('Nova Vale', 'Lyra Vale')
  end

  it 'imports a local sample character as a bookmark' do
    folder = create(:folder, name: 'Discovery')
    post '/api/v1/external/characters/1001/import', params: { folder_id: folder.id }

    expect(response).to have_http_status(:created)
    expect(response.parsed_body.dig('data', 'title')).to eq('Nova Vale')
    expect(response.parsed_body.dig('data', 'description')).to include('Harbor Station')
    expect(response.parsed_body.dig('data', 'folder', 'id')).to eq(folder.id)
    expect(response.parsed_body.dig('data', 'tags').pluck('name')).to include('kind:character', 'source:rick-and-morty')

    get '/api/v1/bookmarks', params: { q: 'Nova', folder_id: folder.id, tag: 'kind:character' }
    expect(response.parsed_body.fetch('data').pluck('title')).to eq(['Nova Vale'])
  end

  it 'returns not found for an unknown character' do
    post '/api/v1/external/characters/9999/import'

    expect(response).to have_http_status(:not_found)
  end
end
