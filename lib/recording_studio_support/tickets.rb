# frozen_string_literal: true

require_relative "tickets/grant_edit"
require_relative "tickets/join_staff"
require_relative "tickets/open"
require_relative "tickets/update"
require_relative "tickets/reopen_from_customer_message"

module RecordingStudioSupport
  # Support tickets live under SupportCenter. The conversation is a tagged
  # MessageGroup on the :support mount, not a parent.
  module Tickets # rubocop:disable Metrics/ModuleLength -- public ticket API and tag lookups stay together
    TICKET_TYPE = "RecordingStudioSupport::SupportTicket"
    TAG_KEY = "support_ticket"
    UNSET = Copy::UNSET

    class AlreadyExists < StandardError
      def message
        Copy.t(
          "messages.already_open",
          default: "This conversation already has a chat."
        )
      end
    end

    module_function

    def open!(...)
      Open.call(...)
    end

    def find!(id)
      recording = ticket_recordings.find_by(id: id) || recording_for_ticket_id!(id)
      recording.recordable
    end

    def update!(...)
      Update.call(...)
    end

    def require_known_priority!(priority)
      return unless Copy.provided?(priority)
      return if SupportTicket::PRIORITIES.include?(priority.to_s)

      raise ArgumentError, "priority must be #{SupportTicket::PRIORITIES.to_sentence(
        two_words_connector: ' or ',
        last_word_connector: ' or '
      )}"
    end

    def current
      current_relation(SupportTicket.all)
    end

    def current_relation(relation)
      relation.joins(current_join_sql)
    end

    def current_join_sql
      connection = ActiveRecord::Base.connection
      recordings = RecordingStudio::Recording.table_name
      quoted_recordings = connection.quote_table_name(recordings)
      quoted_tickets = connection.quote_table_name(SupportTicket.table_name)
      type = connection.quote(TICKET_TYPE)
      kept = RecordingStudio.kept_sql(recordings)
      "INNER JOIN #{quoted_recordings} ON #{quoted_recordings}.recordable_id = #{quoted_tickets}.id " \
        "AND #{quoted_recordings}.recordable_type = #{type} AND #{kept}"
    end

    def for_message_group_ids(message_group_ids)
      ids = Array(message_group_ids).compact
      return SupportTicket.none if ids.empty?

      ticket_ids = tagged_ticket_recordings(ids).map(&:recordable_id)
      SupportTicket.where(id: ticket_ids).order(created_at: :desc)
    end

    def tickets_by_group_id(message_group_ids)
      ids = Array(message_group_ids).compact
      return {} if ids.empty?

      tagged_ticket_recordings(ids).each_with_object({}) do |ticket_recording, map|
        group_id = group_id_for_ticket_recording(ticket_recording)
        next if group_id.blank?

        map[group_id] = ticket_recording.recordable
      end
    end

    def group_recording_for(ticket)
      recording = ticket_recording_for(ticket)
      return if recording.blank?

      mount = Messages.ensure_message_mount
      return if mount.blank?

      RecordingStudioMessages.tagged_group_recordings(
        mount_recording: mount,
        tags: { TAG_KEY => recording }
      ).first
    end

    def ticket_recordings
      RecordingStudio::Recording.kept.where(recordable_type: TICKET_TYPE)
    end

    def recording_for!(ticket)
      recording_for_ticket_id!(ticket.id)
    end

    def recording_for_ticket_id!(id)
      recording = ticket_recordings.find_by(recordable_id: id)
      recording ||= recording_for_snapshot_id(id)
      raise ActiveRecord::RecordNotFound if recording.blank?

      recording
    end

    def recording_for_snapshot_id(id)
      event = RecordingStudio::Event.where(recordable_type: TICKET_TYPE, recordable_id: id)
                                    .or(RecordingStudio::Event.where(previous_recordable_type: TICKET_TYPE,
                                                                     previous_recordable_id: id))
                                    .order(occurred_at: :desc)
                                    .first
      return if event.blank?

      ticket_recordings.find_by(id: event.recording_id)
    end

    def for_actor(actor)
      return SupportTicket.none if actor.blank?

      tickets = for_message_group_ids(viewable_group_recording_ids(actor))
      return tickets unless Messages.support_team_actor?(actor)

      created_by(actor, tickets)
    end

    def visible_to?(actor, ticket)
      return false if actor.blank? || ticket.blank?

      group = group_recording_for(ticket)
      return false if group.blank?
      return false unless RecordingStudioAccessible.authorized?(actor: actor, recording: group, role: :view)
      return true unless Messages.support_team_actor?(actor)

      opened_by?(actor, ticket)
    end

    def opened_by?(actor, ticket)
      recording = ticket_recording_for(ticket)
      return false if recording.blank?

      created_events_for(actor).exists?(recording_id: recording.id)
    end

    # Inherited :view lists every ticket. A support-team person's own list is
    # the tickets they created.
    def created_by(actor, tickets)
      created_ids = created_events_for(actor).where(
        recording_id: ticket_recordings.where(recordable_id: tickets.select(:id)).select(:id)
      ).select(:recording_id)
      tickets.where(id: ticket_recordings.where(id: created_ids).select(:recordable_id))
    end

    def created_events_for(actor)
      RecordingStudio::Event.by_actor(actor).with_action("created")
    end
    private_class_method :created_events_for

    def viewable_group_recording_ids(actor) # rubocop:disable Metrics/MethodLength -- mount then tag filter
      mount = Messages.ensure_message_mount(actor: actor)
      return [] if mount.blank?

      group_ids = RecordingStudioMessages.viewable_group_recordings(
        actor: actor,
        mount_recording: mount
      ).map(&:id)
      return [] if group_ids.empty?

      RecordingStudioMessages::MessageGroupTag.where(
        key: TAG_KEY,
        message_group_recording_id: group_ids
      ).pluck(:message_group_recording_id)
    end

    def ticket_recording_for(ticket)
      return if ticket.blank?
      return unless ticket.respond_to?(:id)
      return if ticket.id.blank?

      ticket_recordings.find_by(recordable_id: ticket.id) || recording_for_snapshot_id(ticket.id)
    end

    def tagged_ticket_recordings(group_ids)
      tag_rows = RecordingStudioMessages::MessageGroupTag.where(
        key: TAG_KEY,
        message_group_recording_id: group_ids
      )
      ticket_recordings.where(id: tag_rows.select(:tagged_recording_id)).includes(:recordable)
    end

    def group_id_for_ticket_recording(ticket_recording)
      RecordingStudioMessages::MessageGroupTag.find_by(
        key: TAG_KEY,
        tagged_recording_id: ticket_recording.id
      )&.message_group_recording_id
    end
  end
end
