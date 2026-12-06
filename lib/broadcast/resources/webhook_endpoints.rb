# frozen_string_literal: true

module Broadcast
  module Resources
    class WebhookEndpoints < Base
      def list(**params)
        get('/api/v1/webhook_endpoints', params)
      end

      def get_endpoint(id)
        get("/api/v1/webhook_endpoints/#{id}")
      end

      def create(**attrs)
        post('/api/v1/webhook_endpoints', { webhook_endpoint: attrs })
      end

      def update(id, **attrs)
        patch("/api/v1/webhook_endpoints/#{id}", { webhook_endpoint: attrs })
      end

      def delete(id)
        @client.request(:delete, "/api/v1/webhook_endpoints/#{id}")
      end

      def test(id, event_type: 'test.webhook')
        post("/api/v1/webhook_endpoints/#{id}/test", { event_type: event_type })
      end

      def deliveries(id, **params)
        get("/api/v1/webhook_endpoints/#{id}/deliveries", params)
      end

      # Send a delivery's event again now, as a new delivery with the same event id (so the
      # receiver can drop a copy it already handled) and a new timestamp and signature.
      # Returns the new delivery: status 'queued', or 'held' while the endpoint is delayed.
      # Raises ValidationError (422) when the endpoint is inactive or the plugin that sends
      # the event is off. Broadcast 3.14+.
      def retry_delivery(id, delivery_id)
        post("/api/v1/webhook_endpoints/#{id}/deliveries/#{delivery_id}/retry")
      end
    end
  end
end
