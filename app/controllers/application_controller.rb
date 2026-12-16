# frozen_string_literal: true

class ApplicationController < ActionController::API
  include Pagy::Method

  rescue_from ActiveRecord::RecordNotFound, with: :render_not_found
  rescue_from ActiveRecord::RecordInvalid, with: :render_unprocessable_entity

  private

  def render_not_found(exception)
    render json: { error: { code: 'not_found', message: exception.message } }, status: :not_found
  end

  def render_unprocessable_entity(exception)
    render json: {
      error: {
        code: 'validation_failed',
        message: 'Validation failed',
        details: exception.record.errors.to_hash
      }
    }, status: :unprocessable_content
  end
end
