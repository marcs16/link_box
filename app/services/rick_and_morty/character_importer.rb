# frozen_string_literal: true

module RickAndMorty
  class CharacterImporter
    def initialize(client: Client.new)
      @client = client
    end

    def call(id:, folder_id: nil)
      character = client.character(id)

      Bookmark.create!(
        title: character.fetch('name'),
        url: "https://rickandmortyapi.com/api/character/#{character.fetch('id')}",
        description: description_for(character),
        folder_id:
      )
    end

    private

    attr_reader :client

    def description_for(character)
      [
        "Status: #{character['status']}",
        "Species: #{character['species']}",
        "Origin: #{character.dig('origin', 'name')}"
      ].join(' | ')
    end
  end
end
