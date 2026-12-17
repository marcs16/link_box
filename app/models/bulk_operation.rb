# frozen_string_literal: true

class BulkOperation < ApplicationRecord
  STATUSES = %w[pending completed failed].freeze

  validates :idempotency_key, presence: true, uniqueness: true
  validates :operation_type, presence: true
  validates :status, inclusion: { in: STATUSES }
end
