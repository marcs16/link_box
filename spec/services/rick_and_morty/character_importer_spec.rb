# frozen_string_literal: true

require 'rails_helper'

RSpec.describe RickAndMorty::CharacterImporter do
  let(:client) { instance_double(RickAndMorty::Client) }

  it 'creates a bookmark from a fictional character' do
    allow(client).to receive(:character).with('1').and_return(
      {
        'id' => '1',
        'name' => 'Rick Sanchez',
        'status' => 'Alive',
        'species' => 'Human',
        'origin' => { 'name' => 'Earth (C-137)' }
      }
    )

    bookmark = described_class.new(client:).call(id: '1')

    expect(bookmark.title).to eq('Rick Sanchez')
    expect(bookmark.url).to eq('https://rickandmortyapi.com/api/character/1')
    expect(bookmark.description).to include('Species: Human')
  end
end
