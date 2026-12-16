# frozen_string_literal: true

class BookmarkSerializer
  def initialize(bookmark)
    @bookmark = bookmark
  end

  def as_json
    {
      id: bookmark.id,
      title: bookmark.title,
      url: bookmark.url,
      description: bookmark.description,
      favorite: bookmark.favorite,
      archived: bookmark.archived,
      folder: bookmark.folder&.slice(:id, :name),
      tags: bookmark.tags.map { |tag| tag.slice(:id, :name) },
      created_at: bookmark.created_at,
      updated_at: bookmark.updated_at
    }
  end

  private

  attr_reader :bookmark
end
