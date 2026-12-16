# frozen_string_literal: true

module Api
  module V1
    class TagsController < ApplicationController
      def index
        render json: { data: Tag.order(:name).as_json(only: %i[id name created_at updated_at]) }
      end

      def create
        tag = Tag.create!(tag_params)
        render json: { data: tag }, status: :created
      end

      def update
        tag.update!(tag_params)
        render json: { data: tag }
      end

      def destroy
        tag.destroy!
        head :no_content
      end

      private

      def tag
        @tag ||= Tag.find(params.expect(:id))
      end

      def tag_params
        params.expect(tag: [:name])
      end
    end
  end
end
