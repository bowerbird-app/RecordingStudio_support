# frozen_string_literal: true

module RecordingStudioSupport
  module Admin
    class OpenTicketsScreen < RecordingStudioAdmin::Screen
      key "open_tickets"
      icon :inbox
      title "Open tickets"
      subtitle "Oldest first. Still waiting."
      blast_radius :site

      SUBJECT_VALUE = ->(row, _context) { row.subject }
      WAIT_VALUE = ->(row, _context) { wait_label(row) }
      PRIORITY_VALUE = ->(row, _context) { row.priority.to_s.humanize }
      INBOX_URL = ->(row, _context) { inbox_path(row) }

      query do |_context|
        tickets
      end

      table do
        title "\u00A0"
        hide_count
        column :subject, title: "Subject", sortable: false, value: SUBJECT_VALUE
        column :waiting, title: "Waiting", sortable: false, value: WAIT_VALUE
        column :priority, title: "Priority", sortable: false, value: PRIORITY_VALUE
        column :created_at, title: "Opened"
        action :inbox, text: "Open", icon: "chat-bubble-left-right", url: INBOX_URL
        paginate per_page: 25
        default_sort :created_at, direction: :asc
      end

      def self.path
        "/admin/screens/open_tickets"
      end

      def self.tickets
        RecordingStudioSupport::Tickets.current.where(status: "open")
                                       .order("recording_studio_recordings.created_at ASC")
      end

      def self.wait_label(ticket)
        created_at = opened_at(ticket)
        return age_label(nil) if created_at.blank?

        age_label(Time.current - created_at)
      end

      def self.age_label(seconds)
        return "None" if seconds.nil?

        total = seconds.to_i
        return "0s" if total <= 0

        days, remainder = total.divmod(86_400)
        hours, remainder = remainder.divmod(3_600)
        minutes, secs = remainder.divmod(60)
        format_age_parts(days, hours, minutes, secs)
      end

      def self.format_age_parts(days, hours, minutes, secs)
        parts = []
        parts << "#{days}d" if days.positive?
        parts << "#{hours}h" if hours.positive?
        parts << "#{minutes}m" if minutes.positive? && days.zero?
        parts << "#{secs}s" if parts.empty?
        parts.join(" ")
      end

      def self.inbox_path(ticket)
        group_id = inbox_group_id(ticket)
        return Queries.support_inbox_path if group_id.blank?

        "#{Queries.support_inbox_path}?group_id=#{group_id}"
      end

      def self.opened_at(ticket)
        return ticket.created_at unless ticket.respond_to?(:id) && ticket.id.present?

        Tickets.recording_for_snapshot_id(ticket.id)&.created_at ||
          Tickets.ticket_recordings.find_by(recordable_id: ticket.id)&.created_at ||
          ticket.created_at
      end

      def self.inbox_group_id(ticket)
        Tickets.group_recording_for(ticket)&.id
      end
    end
  end
end
