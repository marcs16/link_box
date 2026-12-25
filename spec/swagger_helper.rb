# frozen_string_literal: true

require 'rails_helper'

RSpec.configure do |config|
  config.openapi_root = Rails.root.join('swagger').to_s
  config.openapi_format = :yaml
  config.openapi_specs = {
    'v1/swagger.yaml' => {
      openapi: '3.0.1',
      info: { title: 'Link Box API', version: 'v1' },
      servers: [{ url: 'http://localhost:3000', description: 'Local development' }]
    }
  }
end
