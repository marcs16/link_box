# frozen_string_literal: true

require 'rails_helper'

RSpec.configure do |config|
  config.openapi_root = Rails.root.join('swagger').to_s
  config.openapi_format = :yaml
  config.openapi_specs = {
    'v1/swagger.yaml' => {
      openapi: '3.0.1',
      info: { title: 'Link Box API', version: 'v1' },
      servers: [{ url: 'http://localhost:3000', description: 'Local development' }],
      components: {
        schemas: {
          bookmark: {
            type: :object, required: %w[id title url favorite archived tags],
            properties: {
              id: { type: :integer }, title: { type: :string }, url: { type: :string },
              description: { type: :string, nullable: true }, favorite: { type: :boolean },
              archived: { type: :boolean }, folder: { type: :object, nullable: true },
              tags: { type: :array, items: { type: :object } },
              created_at: { type: :string }, updated_at: { type: :string }
            }
          },
          bookmark_response: {
            type: :object, required: ['data'],
            properties: { data: { '$ref' => '#/components/schemas/bookmark' } }
          },
          bookmarks_response: {
            type: :object, required: %w[data meta],
            properties: {
              data: { type: :array, items: { '$ref' => '#/components/schemas/bookmark' } },
              meta: { type: :object, required: %w[page pages count], properties: {
                page: { type: :integer }, pages: { type: :integer }, count: { type: :integer }
              } }
            }
          },
          named_record: {
            type: :object, required: %w[id name],
            properties: { id: { type: :integer }, name: { type: :string } }
          },
          named_response: {
            type: :object, required: ['data'],
            properties: { data: { '$ref' => '#/components/schemas/named_record' } }
          },
          named_collection: {
            type: :object, required: ['data'],
            properties: { data: { type: :array, items: { '$ref' => '#/components/schemas/named_record' } } }
          },
          export_response: {
            type: :object, required: ['data'],
            properties: { data: { type: :object, required: %w[id format status], properties: {
              id: { type: :integer }, format: { type: :string }, status: { type: :string },
              content: { type: :string, nullable: true }, error: { type: :string, nullable: true }
            } } }
          },
          bulk_response: {
            type: :object, required: ['data'], properties: {
              data: { type: :object, required: %w[operation_id status result], properties: {
                operation_id: { type: :integer }, status: { type: :string },
                result: { type: :object, properties: {
                  updated_count: { type: :integer }, bookmark_ids: { type: :array, items: { type: :integer } }
                } }
              } }
            }
          },
          characters_response: {
            type: :object, required: %w[data meta], properties: {
              data: { type: :array, items: { type: :object } }, meta: { type: :object }
            }
          },
          error_response: {
            type: :object, required: ['error'], properties: {
              error: { type: :object, required: %w[code message], properties: {
                code: { type: :string }, message: { type: :string }
              } }
            }
          }
        }
      }
    }
  }
end
