# frozen_string_literal: true

module RecordingStudioSupport
  module Tickets
    # Seats a support-team person on the ticket conversation they just replied in.
    # API clients never join. There is no un-join.
    class JoinStaff
      def self.call(group:, actor:, **)
        new(group:, actor:).call
      end

      def initialize(group:, actor:)
        @group = group
        @actor = actor
      end

      def call
        return if @group.blank?
        return if ticket.blank?
        return unless RecordingStudioSupport::Api::Access.person?(@actor)
        return unless Messages.support_team_actor?(@actor)
        return if opening_send?

        @group.with_lock do
          return if already_direct_member?

          GrantEdit.call(group: @group, actor: @actor)
        end
      end

      private

      def ticket
        @ticket ||= Tickets.tickets_by_group_id([@group.id])[@group.id]
      end

      def already_direct_member?
        RecordingStudioAccessible.access_recordings_for_actor(
          recording: @group,
          actor: @actor
        ).any?
      end

      def opening_send?
        return false unless Tickets.opened_by?(@actor, ticket)

        RecordingStudioMessages.message_recordings(@group).count <= 1
      end
    end
  end
end
