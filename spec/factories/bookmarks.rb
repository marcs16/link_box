# frozen_string_literal: true

FactoryBot.define do
  factory :bookmark do
    sequence(:title) { |n| "Bookmark #{n}" }
    sequence(:url) { |n| "https://example.test/resources/#{n}" }
    description { 'Synthetic bookmark used for testing' }
    favorite { false }
    archived { false }
  end
end
