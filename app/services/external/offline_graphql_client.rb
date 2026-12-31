# frozen_string_literal: true

module External
  class OfflineGraphqlClient
    PAGE_SIZE = 2

    def execute(query:, variables: {})
      case query
      when RickAndMorty::Client::CHARACTER_SEARCH
        { 'characters' => search(variables) }
      when RickAndMorty::Client::CHARACTER
        { 'character' => characters.find { |item| item['id'] == variables[:id].to_s } }
      else
        raise ArgumentError, 'Unsupported offline GraphQL query'
      end
    end

    private

    def characters
      JSON.parse(Rails.root.join('db/fixtures/characters.json').read)
    end

    def search(variables)
      name = variables[:name].to_s.downcase
      results = characters.select { |item| item.fetch('name').downcase.include?(name) }
      page = [variables[:page].to_i, 1].max
      pages = (results.size.to_f / PAGE_SIZE).ceil
      {
        'info' => { 'count' => results.size, 'pages' => pages,
                    'next' => page < pages ? page + 1 : nil, 'prev' => page > 1 && page <= pages ? page - 1 : nil },
        'results' => results.slice((page - 1) * PAGE_SIZE, PAGE_SIZE) || []
      }
    end
  end
end
