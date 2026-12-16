# frozen_string_literal: true

Rails.application.routes.draw do
  get '/up', to: proc { [200, { 'Content-Type' => 'application/json' }, ['{"status":"ok"}']] }

  namespace :api do
    namespace :v1 do
      resources :bookmarks
      resources :folders, except: :show
      resources :tags, except: :show
    end
  end
end
