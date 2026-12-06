# frozen_string_literal: true

module Broadcast
  module Resources
    class Sequences < Base
      def list(**params)
        get('/api/v1/sequences', params)
      end

      # include_steps: true adds the step summaries. version: 'live' (the published steps) or
      # 'draft' picks which steps; the default is the draft when one exists. Broadcast 3.14+
      # for version:.
      def get_sequence(id, include_steps: false, version: nil)
        params = include_steps ? { include_steps: true } : {}
        params[:version] = version unless version.nil?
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

      # --- Draft and live versions (Broadcast 3.14+) ---
      #
      # While subscribers are on a sequence's steps (`live` in the sequence JSON), step
      # creates, updates, deletes and moves go to an unpublished draft (the response has the
      # warning `saved_to_draft`), and subscribers keep following the published steps.

      # The draft: what publishing it changes (added, changed, removed, moved public step
      # ids), the removed steps with subscribers and where they move, and the errors that
      # stop a publish (`publishable`). Read-only; `has_draft` is false with no draft.
      def draft(sequence_id)
        get("/api/v1/sequences/#{sequence_id}/draft")
      end

      # Makes the draft the live version. Step ids stay the same; subscribers on a removed
      # step move to the next step that survives. Cannot be undone: read `draft` first.
      # Raises ValidationError (422) when there is no draft or it is not valid (`errors`
      # with codes no_draft, entry_point_count, missing_parent, missing_branches,
      # invalid_step); nothing is changed then.
      def publish(sequence_id)
        post("/api/v1/sequences/#{sequence_id}/publish")
      end

      # Deletes the draft; the published steps stay as they are. Raises ValidationError
      # (422, code no_draft) when there is no draft.
      def discard_draft(sequence_id)
        @client.request(:delete, "/api/v1/sequences/#{sequence_id}/draft")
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

      # version: 'live' or 'draft' (Broadcast 3.14+). The default is the draft when one
      # exists, else the published steps. Step ids are public ids in both versions.
      def list_steps(sequence_id, version: nil)
        get("/api/v1/sequences/#{sequence_id}/steps", version_params(version))
      end

      def get_step(sequence_id, step_id, version: nil)
        get("/api/v1/sequences/#{sequence_id}/steps/#{step_id}", version_params(version))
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

      private

      def version_params(version)
        version.nil? ? {} : { version: version }
      end
    end
  end
end
