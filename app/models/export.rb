# frozen_string_literal: true

class Export < ApplicationRecord
  FORMATS = %w[json csv].freeze
  STATUSES = %w[pending processing completed failed].freeze

  validates :format, inclusion: { in: FORMATS }
  validates :status, inclusion: { in: STATUSES }

  def completed?
    status == 'completed'
  end
end
