# frozen_string_literal: true

module Broadcast
  module Resources
    class Broadcasts < Base
      def list(**params)
        get('/api/v1/broadcasts', params)
      end

      def get_broadcast(id)
        get("/api/v1/broadcasts/#{id}")
      end

      def create(**attrs)
        post('/api/v1/broadcasts', attrs)
      end

      def update(id, **attrs)
        patch("/api/v1/broadcasts/#{id}", attrs)
      end

      def delete(id)
        @client.request(:delete, "/api/v1/broadcasts/#{id}")
      end

      def send_broadcast(id)
        post("/api/v1/broadcasts/#{id}/send_broadcast")
      end

      def schedule(id, scheduled_send_at:, scheduled_timezone:)
        post("/api/v1/broadcasts/#{id}/schedule_broadcast", {
               scheduled_send_at: scheduled_send_at,
               scheduled_timezone: scheduled_timezone
             })
      end

      def cancel_schedule(id)
        post("/api/v1/broadcasts/#{id}/cancel_schedule")
      end

      def statistics(id)
        get("/api/v1/broadcasts/#{id}/statistics")
      end

      def statistics_timeline(id, **params)
        get("/api/v1/broadcasts/#{id}/statistics/timeline", params)
      end

      def statistics_links(id, **params)
        get("/api/v1/broadcasts/#{id}/statistics/links", params)
      end

      # Why a broadcast is slow, stuck or failing: progress, pacing, errors, server room,
      # an estimate and findings. Broadcast 3.13+.
      def diagnostics(id)
        get("/api/v1/broadcasts/#{id}/diagnostics")
      end

      # The email as the send builds it: subject, preheader, html (the whole document, with the
      # footer, open pixel and tracked links) and text. Pass subscriber_id: to run the merge tags
      # for that subscriber (needs the subscribers read permission too); without it the merge
      # tags get the preview's sample values. Read-only. Broadcast 3.14+.
      def rendered(id, subscriber_id: nil)
        params = {}
        params[:subscriber_id] = subscriber_id unless subscriber_id.nil?
        get("/api/v1/broadcasts/#{id}/rendered", params)
      end
    end
  end
end
