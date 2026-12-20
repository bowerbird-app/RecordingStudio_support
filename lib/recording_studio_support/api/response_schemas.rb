# frozen_string_literal: true

module RecordingStudioSupport
  module Api
    module ResponseSchemas
      RECORDING_ID = "a1b2c3d4-e5f6-7890-abcd-ef1234567890"
      ROOT_ID = "5ed47afc-f67f-4f4a-af7b-8f62f2eec85f"
      PARENT_ID = "f8792164-4d83-4810-8c89-6484feff5d28"
      CREATED_AT = "2026-12-08T12:00:00Z"
      PAGE_TITLE = "How do I get a receipt?"
      PAGE_BODY = "<p>Open Billing.</p>"
      RECORDING_REQUIRED = %w[id type root_id created_at updated_at].freeze
      COLLECTION_REQUIRED = %w[resource type records meta].freeze
      META_REQUIRED = %w[limit sort order has_more next_pagination_token].freeze
      ITEM_BUILDERS = {
        ["RecordingStudioSupport::SupportPage", :show] => :page_recording,
        ["RecordingStudioSupport::SupportPage", :create] => :page_recording,
        ["RecordingStudioSupport::SupportPage", :update] => :page_recording,
        ["RecordingStudioSupport::SupportSection", :show] => :section_recording,
        ["RecordingStudioSupport::SupportSection", :create] => :section_recording,
        ["RecordingStudioSupport::SupportSection", :update] => :section_recording,
        ["RecordingStudioSupport::SupportCenter", :show] => :center_recording,
        ["RecordingStudioSupport::SupportCenter", :create] => :center_recording,
        ["RecordingStudioSupport::SupportTicket", :show] => :ticket_recording,
        ["RecordingStudioSupport::SupportTicket", :create] => :ticket_recording,
        ["RecordingStudioSupport::SupportTicket", :update] => :ticket_recording
      }.freeze
      MESSAGE_BUILDERS = {
        list_support_ticket_messages: :message_list,
        reply_to_support_ticket: :message,
        mark_support_ticket_read: :ticket_recording
      }.freeze

      module_function

      def response_docs_supported?
        return false unless defined?(RecordingStudioApi::Lookup)

        methods = RecordingStudioApi::Lookup.private_instance_methods(false)
        return true if methods.include?(:documented_schema)
        return false unless defined?(RecordingStudioApi::RecordResponseSchema)

        RecordingStudioApi::RecordResponseSchema.respond_to?(:explicit_schema)
      end

      def documented(openapi, description, schema, status: "200")
        return openapi unless response_docs_supported?

        openapi.merge(responses: json_response(description, schema, status))
      end

      def documented_operation(openapi, type, operation, api: :public)
        schema = schema_for(type, operation, api: api)
        return openapi unless schema

        documented(openapi, response_description(openapi), schema, status: status_for(operation))
      end

      def schema_for(type, operation, api: :public)
        if type.to_s == PAGE_TYPE && %i[show create update].include?(operation.to_sym)
          return operations_page_recording if api.to_s == "operations"

          return page_recording
        end

        name = ITEM_BUILDERS[[type.to_s, operation.to_sym]]
        name && public_send(name)
      end

      def message_schema_for(name)
        builder = MESSAGE_BUILDERS[name.to_sym]
        builder && public_send(builder)
      end

      def page_collection
        collection("support_pages", "SupportPage", page_recording, query: "receipt")
      end

      def page_recording
        recording(PAGE_TYPE, page_fields, required: RECORDING_REQUIRED + %w[title])
      end

      def operations_page_recording
        recording(PAGE_TYPE, operations_page_fields, required: RECORDING_REQUIRED + %w[title status])
      end

      def section_recording
        recording(SECTION_TYPE, section_fields, required: RECORDING_REQUIRED + %w[title slug])
      end

      def center_recording
        recording(CENTER_TYPE, {}, required: RECORDING_REQUIRED)
      end

      def ticket_recording
        recording(TICKET_TYPE, ticket_fields, required: RECORDING_REQUIRED + %w[subject status priority])
      end

      def message_list
        item = message
        object_schema(
          { records: { type: "array", items: item, description: "Conversation messages, oldest first." } },
          { records: [item[:example]] },
          required: %w[records]
        )
      end

      def message
        object_schema(message_properties, message_example, required: %w[id type])
      end

      def unread_count
        count = { type: "integer", minimum: 0, example: 1, description: "Unread tickets for this person." }
        object_schema({ unread_count: count }, { unread_count: 1 }, required: %w[unread_count])
      end
    end
  end
end

require_relative "response_schema_collections"
require_relative "response_schema_fields"
