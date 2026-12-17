# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Bookmarks::BulkUpdate do
  let!(:bookmarks) { create_list(:bookmark, 2, favorite: false) }

  it 'updates multiple bookmarks atomically' do
    operation = described_class.new(
      ids: bookmarks.map(&:id),
      attributes: { favorite: true },
      idempotency_key: 'bulk-123'
    ).call

    expect(operation.status).to eq('completed')
    expect(operation.result_payload.fetch('updated_count')).to eq(2)
    expect(Bookmark.where(id: bookmarks.map(&:id)).pluck(:favorite)).to all(be(true))
  end

  it 'returns the existing completed operation for the same request' do
    service = described_class.new(
      ids: bookmarks.map(&:id),
      attributes: { archived: true },
      idempotency_key: 'bulk-456'
    )

    first = service.call
    second = service.call

    expect(second.id).to eq(first.id)
    expect(BulkOperation.where(idempotency_key: 'bulk-456').count).to eq(1)
  end

  it 'rejects reuse of an idempotency key with a different payload' do
    described_class.new(
      ids: [bookmarks.first.id],
      attributes: { favorite: true },
      idempotency_key: 'bulk-conflict'
    ).call

    expect do
      described_class.new(
        ids: [bookmarks.last.id],
        attributes: { favorite: true },
        idempotency_key: 'bulk-conflict'
      ).call
    end.to raise_error(IdempotencyConflictError)
  end
end
