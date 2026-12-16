# frozen_string_literal: true

class Folder < ApplicationRecord
  has_many :bookmarks, dependent: :nullify

  validates :name, presence: true, length: { maximum: 80 }, uniqueness: { case_sensitive: false }
end
