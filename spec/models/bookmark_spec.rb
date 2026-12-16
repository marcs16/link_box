# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Bookmark, type: :model do
  it { is_expected.to belong_to(:folder).optional }
  it { is_expected.to have_many(:tags).through(:bookmark_tags) }
  it { is_expected.to validate_presence_of(:title) }
  it { is_expected.to validate_presence_of(:url) }
end
