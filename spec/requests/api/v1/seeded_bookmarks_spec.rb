# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Seeded bookmark filters', type: :request do
  before do
    allow(ENV).to receive(:[]).and_call_original
    allow(ENV).to receive(:[]).with('LINK_BOX_RUN_SEEDS').and_return('1')
    load Rails.root.join('db/seeds.rb')
  end

  it 'combines folder, favorite, archive and tag filters' do
    folder = Folder.find_by!(name: 'Research')
    get '/api/v1/bookmarks', params: { folder_id: folder.id, favorite: true, archived: true, tag: 'graphql' }

    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.fetch('data').pluck('url')).to eq(['https://example.test/filter-2-1-1-1'])
  end

  it 'paginates the seeded collection without repeating records' do
    get '/api/v1/bookmarks', params: { per_page: 5, page: 1 }
    first_page = response.parsed_body.fetch('data').pluck('id')

    get '/api/v1/bookmarks', params: { per_page: 5, page: 2 }
    second_page = response.parsed_body.fetch('data').pluck('id')

    expect(first_page.size).to eq(5)
    expect(second_page.size).to eq(5)
    expect(first_page & second_page).to be_empty
    expect(response.parsed_body.dig('meta', 'count')).to eq(38)
  end
end
