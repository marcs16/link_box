# frozen_string_literal: true

module Bookmarks
  class BulkUpdate
    ALLOWED_ATTRIBUTES = %w[favorite archived folder_id].freeze

    def initialize(ids:, attributes:, idempotency_key:)
      @ids = Array(ids).map(&:to_i).uniq
      @attributes = attributes.to_h.stringify_keys.slice(*ALLOWED_ATTRIBUTES)
      @idempotency_key = idempotency_key.to_s
    end

    def call
      validate_request!

      operation = find_or_create_operation
      return operation if operation.status == 'completed'

      records = Bookmark.where(id: ids).to_a
      missing_ids = ids - records.map(&:id)
      raise ActiveRecord::RecordNotFound, "Bookmarks not found: #{missing_ids.join(', ')}" if missing_ids.any?

      Bookmark.transaction do
        records.each { |bookmark| bookmark.update!(attributes) }

        operation.update!(
          status: 'completed',
          result_payload: {
            updated_count: records.size,
            bookmark_ids: records.map(&:id)
          }
        )
      end

      operation
    rescue StandardError => e
      operation&.update(status: 'failed', result_payload: { error: e.message }) unless operation&.status == 'completed'
      raise
    end

    private

    attr_reader :ids, :attributes, :idempotency_key

    def validate_request!
      raise ArgumentError, 'Idempotency-Key header is required' if idempotency_key.blank?
      raise ArgumentError, 'At least one bookmark id is required' if ids.empty?
      raise ArgumentError, 'No supported attributes were provided' if attributes.empty?
    end

    def find_or_create_operation
      payload = { ids:, attributes: }.deep_stringify_keys

      existing = BulkOperation.find_by(idempotency_key:)
      if existing
        if existing.request_payload != payload
          raise IdempotencyConflictError, 'Idempotency key was already used with a different request'
        end

        return existing
      end

      BulkOperation.create!(
        idempotency_key:,
        operation_type: 'bookmark_bulk_update',
        request_payload: payload
      )
    rescue ActiveRecord::RecordNotUnique
      retry
    end
  end
end
