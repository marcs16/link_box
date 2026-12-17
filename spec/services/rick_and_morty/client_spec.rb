# frozen_string_literal: true

require 'rails_helper'

RSpec.describe RickAndMorty::Client do
  let(:graphql_client) { instance_double(External::GraphqlClient) }
  let(:cache) { ActiveSupport::Cache::MemoryStore.new }
  let(:client) { described_class.new(graphql_client:, cache:) }

  it 'searches characters through GraphQL' do
    response = {
      'characters' => {
        'info' => { 'count' => 1, 'pages' => 1, 'next' => nil, 'prev' => nil },
        'results' => [{ 'id' => '1', 'name' => 'Rick Sanchez' }]
      }
    }

    expect(graphql_client).to receive(:execute).once.and_return(response)

    result = client.characters(name: 'Rick', page: 1)

    expect(result.fetch('results').first.fetch('name')).to eq('Rick Sanchez')
  end

  it 'caches repeated character searches' do
    response = {
      'characters' => {
        'info' => { 'count' => 0 },
        'results' => []
      }
    }

    expect(graphql_client).to receive(:execute).once.and_return(response)

    2.times { client.characters(name: 'Nobody', page: 1) }
  end
end
