# frozen_string_literal: true

module Api
  module V1
    class BookmarksController < ApplicationController
      def index
        scope = BookmarksQuery.new(Bookmark.all, params).call
        pagy, bookmarks = pagy(:offset, scope, limit: page_size)

        render json: {
          data: bookmarks.map { |bookmark| BookmarkSerializer.new(bookmark).as_json },
          meta: {
            page: pagy.page,
            pages: pagy.pages,
            count: pagy.count,
            next: pagy.next,
            prev: pagy.previous
          }
        }
      end

      def show
        fresh_when(bookmark)
        return if performed?

        render json: { data: BookmarkSerializer.new(bookmark).as_json }
      end

      def create
        record = Bookmark.create!(bookmark_params.except(:tag_ids))
        assign_tags(record)
        render json: { data: BookmarkSerializer.new(record.reload).as_json }, status: :created
      end

      def update
        Bookmark.transaction do
          bookmark.update!(bookmark_params.except(:tag_ids))
          assign_tags(bookmark) if bookmark_params.key?(:tag_ids)
        end

        render json: { data: BookmarkSerializer.new(bookmark.reload).as_json }
      end

      def destroy
        bookmark.destroy!
        head :no_content
      end

      def bulk_update
        operation = Bookmarks::BulkUpdate.new(
          ids: bulk_update_params[:ids],
          attributes: bulk_update_params[:attributes],
          idempotency_key: request.headers['Idempotency-Key']
        ).call

        render json: {
          data: {
            operation_id: operation.id,
            status: operation.status,
            result: operation.result_payload
          }
        }
      end

      private

      def bookmark
        @bookmark ||= Bookmark.includes(:folder, :tags).find(params.expect(:id))
      end

      def bookmark_params
        params.expect(
          bookmark: [:title, :url, :description, :folder_id, :favorite, :archived, { tag_ids: [] }]
        )
      end

      def bulk_update_params
        params.expect(bulk_update: [{ ids: [], attributes: %i[favorite archived folder_id] }])
      end

      def assign_tags(record)
        return unless bookmark_params.key?(:tag_ids)

        record.tags = Tag.where(id: bookmark_params[:tag_ids])
      end

      def page_size
        params.fetch(:per_page, 20).to_i.clamp(1, 100)
      end
    end
  end
end
