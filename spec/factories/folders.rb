# frozen_string_literal: true

FactoryBot.define do
  factory :folder do
    sequence(:name) { |n| "Folder #{n}" }
  end
end
