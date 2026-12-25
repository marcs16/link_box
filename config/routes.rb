# frozen_string_literal: true

Rails.application.routes.draw do
  mount Rswag::Api::Engine => '/api-docs'
  mount Rswag::Ui::Engine => '/api-docs'

  get '/up', to: proc { [200, { 'Content-Type' => 'application/json' }, ['{"status":"ok"}']] }

  namespace :api do
    namespace :v1 do
      resources :bookmarks do
        collection do
          patch :bulk_update
        end
      end

      resources :folders, except: :show
      resources :tags, except: :show
      resources :exports, only: %i[create show]

      namespace :external do
        resources :characters, only: :index do
          member do
            post :import
          end
        end
      end
    end
  end
end
