# frozen_string_literal: true

module Api
  module V1
    module External
      class CharactersController < ApplicationController
        def index
          result = client.characters(name: params[:name], page: params.fetch(:page, 1))

          render json: {
            data: result.fetch('results'),
            meta: result.fetch('info')
          }
        end

        def import
          bookmark = RickAndMorty::CharacterImporter.new.call(
            id: params[:id],
            folder_id: params[:folder_id]
          )

          render json: {
            data: BookmarkSerializer.new(bookmark).as_json
          }, status: :created
        end

        private

        def client
          @client ||= RickAndMorty::Client.new
        end
      end
    end
  end
end
