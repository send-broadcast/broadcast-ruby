# frozen_string_literal: true

module Broadcast
  module Resources
    class Sequences < Base
      def list(**params)
        get('/api/v1/sequences', params)
      end

      def get_sequence(id, include_steps: false)
        params = include_steps ? { include_steps: true } : {}
        get("/api/v1/sequences/#{id}", params)
      end

      def create(**attrs)
        post('/api/v1/sequences', attrs)
      end

      def update(id, **attrs)
        patch("/api/v1/sequences/#{id}", attrs)
      end

      def delete(id)
        @client.request(:delete, "/api/v1/sequences/#{id}")
      end

      # --- Subscriber enrollment ---

      # Both of these nest the attributes under `subscriber`, because the API
      # reads them with `params.require(:subscriber)`. Sent flat they are
      # rejected outright with "param is missing or the value is empty or
      # invalid: subscriber".
      def add_subscriber(sequence_id, **attrs)
        post("/api/v1/sequences/#{sequence_id}/add_subscriber", { subscriber: attrs })
      end

      def remove_subscriber(sequence_id, email:)
        @client.request(:delete, "/api/v1/sequences/#{sequence_id}/remove_subscriber",
                        { subscriber: { email: email } })
      end

      # Why subscribers do or do not get the sequence email: enrollments by status and step,
      # the due backlog, waiting for server room, errors, server room, an estimate and findings.
      # Broadcast 3.13+.
      def diagnostics(sequence_id)
        get("/api/v1/sequences/#{sequence_id}/diagnostics")
      end

      # Filters (Broadcast 3.13+) are sent only when given: status (active completed paused
      # busy error removed), step_id, and waiting_for_room (true/false).
      def list_subscribers(sequence_id, page: 1, status: nil, step_id: nil, waiting_for_room: nil)
        params = { page: page }
        params[:status] = status unless status.nil?
        params[:step_id] = step_id unless step_id.nil?
        params[:waiting_for_room] = waiting_for_room unless waiting_for_room.nil?
        get("/api/v1/sequences/#{sequence_id}/list_subscribers", params)
      end

      # --- Steps ---

      def list_steps(sequence_id)
        get("/api/v1/sequences/#{sequence_id}/steps")
      end

      def get_step(sequence_id, step_id)
        get("/api/v1/sequences/#{sequence_id}/steps/#{step_id}")
      end

      def create_step(sequence_id, **attrs)
        post("/api/v1/sequences/#{sequence_id}/steps", attrs)
      end

      def update_step(sequence_id, step_id, **attrs)
        patch("/api/v1/sequences/#{sequence_id}/steps/#{step_id}", attrs)
      end

      def move_step(sequence_id, step_id, under_id:)
        post("/api/v1/sequences/#{sequence_id}/steps/#{step_id}/move", { under_id: under_id })
      end

      def delete_step(sequence_id, step_id)
        @client.request(:delete, "/api/v1/sequences/#{sequence_id}/steps/#{step_id}")
      end
    end
  end
end
