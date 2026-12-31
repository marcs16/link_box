# frozen_string_literal: true

raise 'Demo seeds are not available in production' if Rails.env.production?

if !Rails.env.test? || ENV['LINK_BOX_RUN_SEEDS'] == '1'
  folders = %w[Engineering Research Reading].index_with do |name|
    Folder.where('LOWER(name) = ?', name.downcase).first || Folder.create!(name:)
  end
  tags = %w[rails apis graphql testing].index_with do |name|
    Tag.where('LOWER(name) = ?', name.downcase).first || Tag.create!(name:)
  end

  records = [
    { title: 'Rails API Patterns', url: 'https://example.test/rails-api', folder: 'Engineering',
      tags: %w[rails apis], favorite: true, archived: false },
    { title: 'GraphQL Integration Notes', url: 'https://example.test/graphql-integration', folder: 'Engineering',
      tags: %w[graphql apis], favorite: false, archived: false },
    { title: 'Reliable Job Processing', url: 'https://example.test/reliable-jobs', folder: 'Engineering',
      tags: %w[rails testing], favorite: true, archived: false },
    { title: 'Research Dataset', url: 'https://example.test/research-dataset', folder: 'Research',
      tags: %w[testing], favorite: false, archived: false },
    { title: 'Archived API Reference', url: 'https://example.test/archived-api', folder: 'Reading',
      tags: %w[apis], favorite: false, archived: true },
    { title: 'Untagged Reading', url: 'https://example.test/untagged', folder: nil,
      tags: [], favorite: false, archived: false }
  ]

  Bookmark.transaction do
    records.each do |record|
      next if Bookmark.exists?(url: record.fetch(:url))

      bookmark = Bookmark.create!(
        title: record.fetch(:title), url: record.fetch(:url),
        description: 'Synthetic local demonstration data',
        folder: folders[record[:folder]], favorite: record.fetch(:favorite), archived: record.fetch(:archived)
      )
      bookmark.tags = record.fetch(:tags).map { |tag| tags.fetch(tag) }
    end
  end
end
