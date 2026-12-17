# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Api::V1::Exports', type: :request do
  include ActiveJob::TestHelper

  it 'queues a bookmark export and exposes its status' do
    create(:bookmark, favorite: true)

    expect do
      post '/api/v1/exports', params: {
        export: {
          format: 'json',
          filters: { favorite: true }
        }
      }
    end.to have_enqueued_job(ExportBookmarksJob)

    expect(response).to have_http_status(:accepted)

    export_id = response.parsed_body.dig('data', 'id')
    get "/api/v1/exports/#{export_id}"

    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.dig('data', 'status')).to eq('pending')
  end
end
