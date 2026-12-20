# frozen_string_literal: true

module RecordingStudioSupport
  module Api
    module ResponseSchemas
      module_function

      def base_recording_properties
        {
          id: string_field("Recording id.", example: RECORDING_ID),
          type: string_field("Recordable type.", example: PAGE_TYPE),
          root_id: string_field("Root recording id.", example: ROOT_ID, nullable: true),
          parent_id: string_field("Parent recording id.", example: PARENT_ID, nullable: true),
          created_at: time_field("When the recording was created."),
          updated_at: time_field("When the recording was last updated.")
        }
      end
      private_class_method :base_recording_properties

      def recording_example(type_name, extra)
        {
          id: RECORDING_ID, type: type_name, root_id: ROOT_ID, parent_id: PARENT_ID,
          created_at: CREATED_AT, updated_at: CREATED_AT
        }.merge(field_examples(extra))
      end
      private_class_method :recording_example

      def field_examples(extra)
        extra.each_with_object({}) do |(key, field), example|
          example[key] = field[:example] if field.is_a?(Hash) && field.key?(:example)
        end
      end
      private_class_method :field_examples

      def page_fields
        {
          title: string_field("Page title.", example: PAGE_TITLE),
          description: string_field(
            "Short summary. Blank when unset.", example: "Receipts and invoices.", nullable: true
          ),
          icon: string_field("Flatpack icon name, or blank.", example: "document-text", nullable: true),
          body: string_field("Sanitized HTML body.", example: PAGE_BODY, nullable: true)
        }
      end
      private_class_method :page_fields

      def operations_page_fields
        page_fields.merge(PagePublishingSchema.fields)
      end
      private_class_method :operations_page_fields

      def section_fields
        {
          title: string_field("Section title.", example: "Billing"),
          slug: string_field("Section slug.", example: "billing"),
          icon: string_field("Flatpack icon name, or blank.", example: "folder", nullable: true)
        }
      end
      private_class_method :section_fields

      def ticket_fields
        {
          subject: string_field("Short subject for the ticket.", example: "Where is my receipt?"),
          status: enum_field("Ticket status.", SupportTicket::STATUSES, example: "open"),
          priority: enum_field("Ticket priority.", SupportTicket::PRIORITIES, example: "normal"),
          resolved_at: time_field("When the ticket was resolved. Null while it is open.", example: nil)
        }
      end
      private_class_method :ticket_fields

      def message_properties
        {
          id: string_field("Message recording id.", example: RECORDING_ID),
          type: string_field("Message type.", example: "Message"),
          root_id: string_field("Root recording id.", example: ROOT_ID, nullable: true),
          parent_id: string_field("Parent recording id.", example: PARENT_ID, nullable: true),
          created_at: time_field("When the message was recorded."),
          body: string_field("Message text.", example: "Thanks, that fixed it.", nullable: true)
        }
      end
      private_class_method :message_properties

      def message_example
        {
          id: RECORDING_ID, type: "Message", root_id: ROOT_ID, parent_id: PARENT_ID,
          created_at: CREATED_AT, body: "Thanks, that fixed it."
        }
      end
      private_class_method :message_example

      def string_field(description, example:, nullable: false)
        field = { type: "string", description: description, example: example }
        field[:nullable] = true if nullable
        field
      end
      private_class_method :string_field

      def time_field(description, example: CREATED_AT)
        string_field(description, example: example, nullable: true).merge(format: "date-time")
      end
      private_class_method :time_field

      def enum_field(description, values, example:)
        { type: "string", description: description, enum: values, example: example }
      end
      private_class_method :enum_field
    end
  end
end
