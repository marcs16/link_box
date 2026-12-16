# frozen_string_literal: true

class Bookmark < ApplicationRecord
  belongs_to :folder, optional: true
  has_many :bookmark_tags, dependent: :destroy
  has_many :tags, through: :bookmark_tags

  validates :title, presence: true, length: { maximum: 180 }
  validates :url, presence: true, length: { maximum: 2_048 }, format: URI::DEFAULT_PARSER.make_regexp(%w[http https])

  scope :recent, -> { order(created_at: :desc) }
  scope :search, lambda { |query|
    sanitized = sanitize_sql_like(query.to_s.strip)
    where('title ILIKE :query OR description ILIKE :query OR url ILIKE :query', query: "%#{sanitized}%")
  }
end
