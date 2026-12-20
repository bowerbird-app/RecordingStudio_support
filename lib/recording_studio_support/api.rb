# frozen_string_literal: true

module RecordingStudioSupport
  module Api
    PUBLIC_PAGE_TAG = "Support Pages"
    PUBLIC_TICKET_TAG = "Support Ticket"
  end
end

require_relative "api/access"
require_relative "api/lookup"
require_relative "api/payload"
require_relative "api/page_publishing"
require_relative "api/page_publishing_schema"
require_relative "api/serialize"
require_relative "api/response_schemas"
require_relative "api/center_type"
require_relative "api/registration"
require_relative "api/create"
require_relative "api/create_center"
require_relative "api/update"
require_relative "api/destroy"
require_relative "api/index"
require_relative "api/search"
require_relative "api/show"
require_relative "api/show_center"
require_relative "api/move"
require_relative "api/publishable_transition"
require_relative "api/refuse_public_sections"
require_relative "api/refuse_public_centers"
require_relative "api/ticket_access"
require_relative "api/ticket_index"
require_relative "api/ticket_show"
require_relative "api/ticket_open"
require_relative "api/ticket_update"
require_relative "api/ticket_close"
require_relative "api/operation_titles"
require_relative "api/operation_docs"
require_relative "api/ticket_openapi"
require_relative "api/ticket_type"
require_relative "api/ticket_messages"

module RecordingStudioSupport
  module Api
    CENTER_TYPE = "RecordingStudioSupport::SupportCenter"
    SECTION_TYPE = "RecordingStudioSupport::SupportSection"
    PAGE_TYPE = "RecordingStudioSupport::SupportPage"
    TICKET_TYPE = "RecordingStudioSupport::SupportTicket"
    TYPES = [SECTION_TYPE, PAGE_TYPE, CENTER_TYPE].freeze
    SUPPORT_OPENAPI = { tags: ["Support"], tag: { group: "Support" } }.freeze
    PUBLIC_PAGE_OPENAPI = { tags: [PUBLIC_PAGE_TAG], tag: { group: PUBLIC_PAGE_TAG } }.freeze
    PUBLIC_TICKET_OPENAPI = { tags: [PUBLIC_TICKET_TAG], tag: { group: PUBLIC_TICKET_TAG } }.freeze

    class << self
      def register!
        return unless recording_studio_api_available?

        Registration.register!
        Search.register!
        TicketType.register!
        TicketMessages.register!
        TicketClose.register!
        register_openapi!(api: :public, types: [PAGE_TYPE])
        register_openapi!(api: Registration::OPERATIONS_API, types: [SECTION_TYPE, PAGE_TYPE])
        OperationDocs.apply_capability_titles!
        true
      end

      def support_type?(type)
        TYPES.include?(type.to_s)
      end

      def recording_studio_api_available?
        defined?(RecordingStudioApi) &&
          RecordingStudioApi.respond_to?(:register_recordable_type_api) &&
          RecordingStudioApi.respond_to?(:register_resource_handler)
      end

      private

      def register_openapi!(api:, types:)
        types.each do |type|
          existing = RecordingStudioApi.recordable_registration_for(type, api: api)
          base = api == :public && type == PAGE_TYPE ? PUBLIC_PAGE_OPENAPI : SUPPORT_OPENAPI
          RecordingStudioApi.register_recordable_type_api(
            type,
            api: api,
            openapi: OperationDocs.for(type, operations: existing&.operations, openapi: base, api: api),
            operations: existing&.operations
          )
        end
      end
    end
  end
end
