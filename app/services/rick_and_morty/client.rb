# frozen_string_literal: true

module RickAndMorty
  class Client
    ENDPOINT = 'https://rickandmortyapi.com/graphql'
    CACHE_TTL = 10.minutes

    CHARACTER_SEARCH = <<~GRAPHQL
      query Characters($page: Int, $name: String) {
        characters(page: $page, filter: { name: $name }) {
          info {
            count
            pages
            next
            prev
          }
          results {
            id
            name
            status
            species
            type
            gender
            image
            origin {
              name
            }
          }
        }
      }
    GRAPHQL

    CHARACTER = <<~GRAPHQL
      query Character($id: ID!) {
        character(id: $id) {
          id
          name
          status
          species
          type
          gender
          image
          origin {
            name
          }
        }
      }
    GRAPHQL

    def initialize(graphql_client: nil, cache: Rails.cache)
      @graphql_client = graphql_client || default_graphql_client
      @cache = cache
    end

    def characters(name: nil, page: 1)
      cache.fetch(cache_key('characters', page, name), expires_in: CACHE_TTL) do
        graphql_client.execute(
          query: CHARACTER_SEARCH,
          variables: { page: page.to_i, name: name.presence }
        ).fetch('characters')
      end
    end

    def character(id)
      cache.fetch(cache_key('character', id), expires_in: CACHE_TTL) do
        result = graphql_client.execute(query: CHARACTER, variables: { id: id.to_s }).fetch('character')
        raise ActiveRecord::RecordNotFound, 'Character not found' if result.nil?

        result
      end
    end

    private

    attr_reader :graphql_client, :cache

    def default_graphql_client
      return External::GraphqlClient.new(endpoint: ENDPOINT) unless ENV['LINK_BOX_OFFLINE_GRAPHQL'] == '1'

      raise 'Offline GraphQL is restricted to development and test' unless Rails.env.development? || Rails.env.test?

      External::OfflineGraphqlClient.new
    end

    def cache_key(*parts)
      source = graphql_client.is_a?(External::OfflineGraphqlClient) ? 'offline' : 'remote'
      ['rick_and_morty', source, *parts.map { |part| part.to_s.downcase.strip }].join(':')
    end
  end
end
