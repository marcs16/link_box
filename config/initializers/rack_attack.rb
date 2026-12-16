# frozen_string_literal: true

Rack::Attack.cache.store = ActiveSupport::Cache::MemoryStore.new

module Rack
  class Attack
    throttle('api/ip', limit: 120, period: 1.minute) do |request|
      request.ip if request.path.start_with?('/api/')
    end

    self.throttled_responder = lambda do |_request|
      [429, { 'Content-Type' => 'application/json' },
       [{ error: { code: 'rate_limited', message: 'Too many requests' } }.to_json]]
    end
  end
end

Rails.application.config.middleware.use Rack::Attack
