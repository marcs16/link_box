# frozen_string_literal: true

class Tag < ApplicationRecord
  has_many :bookmark_tags, dependent: :destroy
  has_many :bookmarks, through: :bookmark_tags

  validates :name, presence: true, length: { maximum: 40 }, uniqueness: { case_sensitive: false }
end
