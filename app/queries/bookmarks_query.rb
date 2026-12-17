# frozen_string_literal: true

class BookmarksQuery
  def initialize(scope = Bookmark.all, params = {})
    @scope = scope
    @params = params
  end

  def call
    result = scope.includes(:folder, :tags).recent
    result = result.search(params[:q]) if params[:q].present?
    result = result.where(folder_id: params[:folder_id]) if params[:folder_id].present?
    result = result.where(favorite: boolean_param(:favorite)) if params.key?(:favorite)
    result = result.where(archived: boolean_param(:archived)) if params.key?(:archived)
    result = result.joins(:tags).where(tags: { name: params[:tag] }).distinct if params[:tag].present?

    result
  end

  private

  attr_reader :scope, :params

  def boolean_param(key)
    ActiveModel::Type::Boolean.new.cast(params[key])
  end
end
