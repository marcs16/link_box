# frozen_string_literal: true

require 'csv'

class ExportBookmarksJob < ApplicationJob
  queue_as :default

  def perform(export_id)
    export = Export.find(export_id)
    export.update!(status: 'processing')

    bookmarks = BookmarksQuery.new(Bookmark.all, export.filters.symbolize_keys).call

    content =
      case export.format
      when 'json'
        JSON.pretty_generate(bookmarks.map { |bookmark| BookmarkSerializer.new(bookmark).as_json })
      when 'csv'
        generate_csv(bookmarks)
      end

    export.update!(status: 'completed', content:)
  rescue StandardError => e
    export&.update(status: 'failed', error_message: e.message)
    raise
  end

  private

  def generate_csv(bookmarks)
    CSV.generate(headers: true) do |csv|
      csv << %w[id title url description favorite archived folder tags]

      bookmarks.find_each do |bookmark|
        csv << [
          bookmark.id,
          bookmark.title,
          bookmark.url,
          bookmark.description,
          bookmark.favorite,
          bookmark.archived,
          bookmark.folder&.name,
          bookmark.tags.map(&:name).join('|')
        ]
      end
    end
  end
end
