# frozen_string_literal: true

require 'rails_helper'

RSpec.describe RickAndMorty::CharacterImporter do
  let(:client) { instance_double(RickAndMorty::Client) }
  let(:importer) { described_class.new(client:) }

  before do
    allow(client).to receive(:character).with('1').and_return(
      'id' => '1', 'name' => 'Fictional Character', 'status' => 'Alive',
      'species' => 'Human', 'origin' => { 'name' => 'Example' }
    )
  end

  it 'adds default classification and reuses existing tags regardless of case' do
    existing = Tag.create!(name: 'Kind:Character')

    bookmark = importer.call(id: '1')

    expect(bookmark.tags.pluck(:name)).to contain_exactly('Kind:Character', 'source:rick-and-morty')
    expect(bookmark.tags).to include(existing)
  end

  it 'rolls back the bookmark and tags when the target folder is invalid' do
    expect { importer.call(id: '1', folder_id: -1) }.to raise_error(ActiveRecord::InvalidForeignKey)
    expect(Bookmark.count).to eq(0)
    expect(Tag.count).to eq(0)
  end
end
