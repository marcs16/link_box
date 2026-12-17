# frozen_string_literal: true

class ApplicationController < ActionController::API
  include Pagy::Method

  rescue_from ActiveRecord::RecordNotFound, with: :render_not_found
  rescue_from ActiveRecord::RecordInvalid, with: :render_unprocessable_entity
  rescue_from ActionController::ParameterMissing, ArgumentError, with: :render_bad_request
  rescue_from IdempotencyConflictError, with: :render_conflict
  rescue_from ExternalServiceError, with: :render_external_service_error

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

  def render_bad_request(exception)
    render json: { error: { code: 'bad_request', message: exception.message } }, status: :bad_request
  end

  def render_conflict(exception)
    render json: { error: { code: 'idempotency_conflict', message: exception.message } }, status: :conflict
  end

  def render_external_service_error(exception)
    render json: {
      error: {
        code: exception.code,
        message: exception.message,
        details: exception.details
      }
    }, status: :bad_gateway
  end
end
