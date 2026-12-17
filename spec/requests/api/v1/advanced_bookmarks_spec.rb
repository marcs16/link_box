# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Advanced bookmark operations', type: :request do
  describe 'PATCH /api/v1/bookmarks/bulk_update' do
    it 'updates multiple bookmarks with an idempotency key' do
      bookmarks = create_list(:bookmark, 2, favorite: false)

      patch '/api/v1/bookmarks/bulk_update',
            params: {
              bulk_update: {
                ids: bookmarks.map(&:id),
                attributes: { favorite: true }
              }
            },
            headers: { 'Idempotency-Key' => 'request-123' }

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body.dig('data', 'status')).to eq('completed')
      expect(bookmarks.map { |bookmark| bookmark.reload.favorite }).to all(be(true))
    end

    it 'returns conflict when an idempotency key is reused with another request' do
      bookmarks = create_list(:bookmark, 2)

      patch '/api/v1/bookmarks/bulk_update',
            params: {
              bulk_update: {
                ids: [bookmarks.first.id],
                attributes: { archived: true }
              }
            },
            headers: { 'Idempotency-Key' => 'request-conflict' }

      patch '/api/v1/bookmarks/bulk_update',
            params: {
              bulk_update: {
                ids: [bookmarks.last.id],
                attributes: { archived: true }
              }
            },
            headers: { 'Idempotency-Key' => 'request-conflict' }

      expect(response).to have_http_status(:conflict)
      expect(response.parsed_body.dig('error', 'code')).to eq('idempotency_conflict')
    end
  end
end
