# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Demo seeds', type: :model do
  it 'can be loaded twice without duplicates or replacing existing data' do
    load Rails.root.join('db/seeds.rb')
    bookmark = Bookmark.find_by!(url: 'https://example.test/rails-api')
    bookmark.update!(title: 'Custom title')
    counts = [Bookmark.count, Folder.count, Tag.count, BookmarkTag.count]

    load Rails.root.join('db/seeds.rb')

    expect([Bookmark.count, Folder.count, Tag.count, BookmarkTag.count]).to eq(counts)
    expect(bookmark.reload.title).to eq('Custom title')
    expect(Bookmark.find_by!(url: 'https://example.test/untagged').tags).to be_empty
  end
end
