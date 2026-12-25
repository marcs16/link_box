# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'API documentation', type: :request do
  it 'serves the OpenAPI document' do
    get '/api-docs/v1/swagger.yaml'
    expect(response).to have_http_status(:ok)
    expect(response.body).to include('Link Box API')
  end

  it 'serves Swagger UI' do
    get '/api-docs/index.html'
    expect(response).to have_http_status(:ok)
    expect(response.body).to include('swagger-ui')
  end
end
