# frozen_string_literal: true

require_relative "messages/support_team"
require_relative "messages/inbox_access_navigation"
require_relative "messages/panel_header"
require_relative "messages/reopen_on_customer_message"

module RecordingStudioSupport
  # Support ↔ Messages helpers. Mount parent is SupportCenter, key `:support`.
  # Tickets own conversation lifecycle; MessageGroups are tagged per ticket.
  module Messages
    SUPPORT_MOUNT_KEY = :support

    module_function

    def ensure_message_mount(actor: nil)
      center = SupportCenters.current
      return if center.blank?

      center.ensure_message_mount(SUPPORT_MOUNT_KEY, actor: actor)
    end

    def actor_label(actor)
      return present_string(actor.name) if actor.respond_to?(:name)
      return present_string(actor.display_name) if actor.respond_to?(:display_name)
      return present_string(actor.email) if actor.respond_to?(:email)

      nil
    end

    def present_string(value)
      value.to_s.strip.presence
    end

    def direct_member_actors(group)
      return [] if group.blank?

      RecordingStudioAccessible.access_recordings_for(group).filter_map do |access_recording|
        access_recording.recordable&.actor
      end
    end
  end
end
