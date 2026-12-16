# frozen_string_literal: true

module Api
  module V1
    class FoldersController < ApplicationController
      def index
        render json: { data: Folder.order(:name).as_json(only: %i[id name created_at updated_at]) }
      end

      def create
        folder = Folder.create!(folder_params)
        render json: { data: folder }, status: :created
      end

      def update
        folder.update!(folder_params)
        render json: { data: folder }
      end

      def destroy
        folder.destroy!
        head :no_content
      end

      private

      def folder
        @folder ||= Folder.find(params.expect(:id))
      end

      def folder_params
        params.expect(folder: [:name])
      end
    end
  end
end
