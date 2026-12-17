module Api
  module V1
    class ExportsController < ApplicationController
      def create
        export = Export.create!(
          format: export_params.fetch(:format),
          filters: export_params.fetch(:filters, {}).to_h
        )

        ExportBookmarksJob.perform_later(export.id)

        render json: {
          data: serialize(export),
          meta: { status_url: api_v1_export_url(export) }
        }, status: :accepted
      end

      def show
        export = Export.find(params[:id])

        render json: { data: serialize(export) }
      end

      private

      def export_params
        params.require(:export).permit(
          :format,
          filters: %i[q folder_id tag favorite archived]
        )
      end

      def serialize(export)
        {
          id: export.id,
          format: export.format,
          status: export.status,
          content: export.completed? ? export.content : nil,
          error: export.error_message,
          created_at: export.created_at,
          updated_at: export.updated_at
        }
      end
    end
  end
end
