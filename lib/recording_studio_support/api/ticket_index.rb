# frozen_string_literal: true

module RecordingStudioSupport
  module Api
    class TicketIndex < Index
      private

      def authorize_index!
        TicketAccess.authorize_read!(context)
      end

      def filtered_recordings
        search_subjects(filter_tickets(TicketAccess.recordings_for(context)))
      end

      def filter_tickets(relation)
        filters = ticket_filters
        return relation if filters.empty?

        filters.reduce(with_tickets(relation)) do |current, (attribute, value)|
          current.where(ticket_table[attribute].eq(value))
        end
      end

      def search_subjects(relation)
        term = search_term.strip
        return relation if term.blank?

        pattern = "%#{ActiveRecord::Base.sanitize_sql_like(term.downcase)}%"
        quoted = quote_table(RecordingStudioSupport::SupportTicket.table_name)
        with_tickets(relation).where("LOWER(#{quoted}.subject) LIKE ?", pattern)
      end

      def ticket_filters
        raw = filter_param
        return {} if raw.blank?

        hash = filter_hash(raw)
        reject_unknown_filters!(hash)
        accepted_filters(hash)
      end

      def filter_param
        params = context.params
        return unless params.respond_to?(:[])

        params[:filter].presence || params["filter"].presence
      end

      def filter_hash(raw)
        return raw.to_unsafe_h if raw.respond_to?(:to_unsafe_h)
        return raw if raw.is_a?(Hash)

        raise RecordingStudioApi::InvalidActionInputError, "filter must be an object"
      end

      def reject_unknown_filters!(hash)
        unknown = hash.keys.map(&:to_s) - allowed_filters.keys
        return if unknown.empty?

        raise RecordingStudioApi::InvalidActionInputError, unknown_filter_message(unknown)
      end

      def unknown_filter_message(unknown)
        "Unknown filters: #{unknown.join(', ')}. Allowed filters: #{allowed_filters.keys.join(', ')}."
      end

      def allowed_filters
        {
          "status" => RecordingStudioSupport::SupportTicket::STATUSES,
          "priority" => RecordingStudioSupport::SupportTicket::PRIORITIES
        }
      end

      def accepted_filters(hash)
        hash.each_with_object({}) do |(key, value), filters|
          attribute = key.to_s
          next if blank_filter?(value)

          filters[attribute] = allowed_filter_value(attribute, value)
        end
      end

      def blank_filter?(value)
        value.nil? || (value.is_a?(String) && value.strip.empty?)
      end

      def allowed_filter_value(attribute, value)
        unless scalar_filter?(value)
          raise RecordingStudioApi::InvalidActionInputError, "filter[#{attribute}] must be a single value"
        end

        normalized = value.to_s
        allowed = allowed_filters.fetch(attribute)
        return normalized if allowed.include?(normalized)

        raise RecordingStudioApi::InvalidActionInputError, "filter[#{attribute}] must be #{allowed.join(', ')}"
      end

      def scalar_filter?(value)
        value.is_a?(String) || value.is_a?(Numeric) || value == true || value == false
      end

      def with_tickets(relation)
        name = RecordingStudioSupport::SupportTicket.table_name
        return relation if relation.joins_values.any? { |join| join.to_s.include?(name) }

        relation.joins(ticket_join_sql)
      end

      def ticket_join_sql
        recordings = quote_table(RecordingStudio::Recording.table_name)
        tickets = quote_table(RecordingStudioSupport::SupportTicket.table_name)
        type = RecordingStudioSupport::SupportTicket.connection.quote(RecordingStudioSupport::Tickets::TICKET_TYPE)
        "INNER JOIN #{tickets} ON #{tickets}.id = #{recordings}.recordable_id " \
          "AND #{recordings}.recordable_type = #{type}"
      end

      def ticket_table
        RecordingStudioSupport::SupportTicket.arel_table
      end

      def quote_table(name)
        RecordingStudioSupport::SupportTicket.connection.quote_table_name(name)
      end
    end
  end
end
