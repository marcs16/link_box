# frozen_string_literal: true

class ExternalServiceError < StandardError
  attr_reader :code, :details

  def initialize(message, code: 'external_service_error', details: nil)
    super(message)
    @code = code
    @details = details
  end
end
