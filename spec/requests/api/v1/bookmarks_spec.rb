# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Api::V1::Bookmarks', type: :request do
  describe 'GET /api/v1/bookmarks' do
    it 'returns paginated bookmarks' do
      create_list(:bookmark, 2)

      get '/api/v1/bookmarks'

      expect(response).to have_http_status(:ok)
      body = response.parsed_body
      expect(body.fetch('data').size).to eq(2)
      expect(body.fetch('meta')).to include('page', 'pages', 'count')
    end
  end

  describe 'POST /api/v1/bookmarks' do
    it 'creates a bookmark' do
      post '/api/v1/bookmarks', params: {
        bookmark: {
          title: 'Rails Guides',
          url: 'https://guides.rubyonrails.org'
        }
      }

      expect(response).to have_http_status(:created)
      expect(response.parsed_body.dig('data', 'title')).to eq('Rails Guides')
    end
  end
end
