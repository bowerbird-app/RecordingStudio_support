# frozen_string_literal: true

require "test_helper"
require "minitest/mock"

class SupportResponseSchemasTest < ActiveSupport::TestCase
  Schemas = RecordingStudioSupport::Api::ResponseSchemas
  Page = RecordingStudioSupport::Api::PAGE_TYPE
  ENDPOINTS = {
    search_support_pages: :public,
    close_support_ticket: :operations,
    list_support_ticket_messages: :public,
    reply_to_support_ticket: :public,
    mark_support_ticket_read: :public,
    count_unread_support_tickets: :public
  }.freeze

  test "search, close, and reply describe response properties" do
    search = endpoint_schema(:search_support_pages, :public)
    close = endpoint_schema(:close_support_ticket, :operations)
    reply = endpoint_schema(:reply_to_support_ticket, :public)

    assert search.dig(:properties, :records, :items, :properties, :title)
    assert_equal "How do I get a receipt?", search.dig(:example, :records, 0, :title)
    refute search.dig(:properties, :records, :items, :properties).key?(:status)
    refute search.dig(:properties, :records, :items, :properties).key?(:draft)
    refute_equal({}, search[:example])

    assert close.dig(:properties, :subject)
    assert_includes close.dig(:properties, :status, :enum), "open"
    assert_includes close.dig(:properties, :status, :enum), "resolved"
    assert_includes close.dig(:properties, :priority, :enum), "normal"
    assert close[:properties].key?(:resolved_at)
    assert close.dig(:example, :subject)
    refute_equal({}, close[:example])

    assert reply.dig(:properties, :body)
    assert_equal "Message", reply.dig(:example, :type)
    assert_equal "Thanks, that fixed it.", reply.dig(:example, :body)
    refute_equal({}, reply[:example])
  end

  test "openapi document lists those response properties" do
    search = document_schema(:public, "Search support pages", "200")
    close = document_schema(:operations, "Close support ticket", "200")
    reply = document_schema(:public, "Reply to support ticket", "200")
    page = document_schema(:public, "Show support page", "200")
    operations_page = document_schema(:operations, "Show support page", "200")
    section = document_schema(:operations, "Create support section", "201")

    assert_equal "How do I get a receipt?", search.dig("example", "records", 0, "title")
    assert search.dig("properties", "records", "items", "properties", "body")
    refute search.dig("properties", "records", "items", "properties").key?("status")
    assert close.dig("properties", "subject")
    assert_equal "Thanks, that fixed it.", reply.dig("example", "body")
    assert_equal "How do I get a receipt?", page.dig("example", "title")
    refute page.fetch("properties").key?("status")
    refute page.fetch("properties").key?("draft")
    refute page.fetch("properties").key?("seo_title")
    assert_equal "published", operations_page.dig("example", "status")
    assert operations_page.fetch("properties").key?("seo_title")
    assert operations_page.fetch("properties").key?("public_url")
    refute operations_page.fetch("properties").key?("just_published")
    assert_equal "billing", section.dig("example", "slug")
  end

  test "named endpoint tools keep a real output schema" do
    ENDPOINTS.each do |name, api|
      schema = endpoint_schema(name, api)
      assert schema[:properties].present?, name
      refute_equal({}, schema[:example], name)
    end
  end

  test "api 1.31 registers typed support output without a configuration error" do
    assert Gem::Requirement.new(">= 1.31.0").satisfied_by?(Gem::Version.new(RecordingStudioApi::VERSION))

    page = schema_for("RecordingStudioSupport::SupportPage", :public)
    operations_page = schema_for("RecordingStudioSupport::SupportPage", :operations)
    section = schema_for("RecordingStudioSupport::SupportSection", :operations)
    ticket = schema_for("RecordingStudioSupport::SupportTicket", :operations)
    pages = page_relationship_schema

    assert_equal "string", page.dig(:properties, :title, :type)
    assert_equal true, page.dig(:properties, :description, :nullable)
    assert_equal true, page.dig(:properties, :icon, :nullable)
    assert_equal true, page.dig(:properties, :body, :nullable)
    refute page[:properties].key?(:status)
    refute page[:properties].key?(:seo_title)
    assert_equal page.dig(:properties, :title), pages.dig(:properties, :title)
    assert_equal page.dig(:properties, :description), pages.dig(:properties, :description)
    assert_equal page.dig(:properties, :icon), pages.dig(:properties, :icon)
    assert_equal page.dig(:properties, :body), pages.dig(:properties, :body)
    assert_equal "string", operations_page.dig(:properties, :status, :type)
    assert_includes operations_page.dig(:properties, :status, :enum), "draft"
    assert_equal true, operations_page.dig(:properties, :seo_title, :nullable)
    assert_equal "date-time", operations_page.dig(:properties, :publish_at, :format)
    assert_equal operations_page.dig(:properties, :status), pages.dig(:properties, :status)
    assert_equal operations_page.dig(:properties, :public_url), pages.dig(:properties, :public_url)
    refute operations_page[:properties].key?(:just_published)

    assert_equal "string", section.dig(:properties, :slug, :type)
    assert_equal true, section.dig(:properties, :icon, :nullable)
    refute section.dig(:properties, :title).key?(:nullable)

    assert_equal RecordingStudioSupport::SupportTicket::STATUSES, ticket.dig(:properties, :status, :enum)
    assert_equal RecordingStudioSupport::SupportTicket::PRIORITIES, ticket.dig(:properties, :priority, :enum)
    assert_equal "date-time", ticket.dig(:properties, :resolved_at, :format)
    assert_equal true, ticket.dig(:properties, :resolved_at, :nullable)
    assert_equal ticket.dig(:properties, :status, :enum),
                 RecordingStudioSupport::Api::TicketOpenapi.filter_parameter(
                   "status",
                   RecordingStudioSupport::SupportTicket::STATUSES,
                   RecordingStudioSupport::Api::TicketOpenapi::STATUS_DESCRIPTION
                 ).dig(:schema, :enum)
  end

  test "older api registers the same openapi without responses" do
    Schemas.stub(:response_docs_supported?, false) do
      refute RecordingStudioSupport::Api::Search.openapi.key?(:responses)
      refute RecordingStudioSupport::Api::TicketClose.openapi.key?(:responses)

      listed = RecordingStudioSupport::Api::TicketMessages::Registration.member_openapi(
        RecordingStudioSupport::Api::TicketMessages::LIST
      )
      refute listed.key?(:responses)

      page = RecordingStudioSupport::Api::OperationDocs.for(Page, operations: [:show])
      refute page.fetch(:show).key?(:responses)
    end
  end

  private

  def schema_for(type, api)
    RecordingStudioApi::Services::DocumentationCatalog.recording_schema(type, api: api)
  end

  def page_relationship_schema
    registration = RecordingStudioApi.recordable_registration_for(
      "RecordingStudioSupport::SupportSection",
      api: :operations
    )
    relationship = registration.relationships.fetch("pages")
    RecordingStudioApi::Services::DocumentationCatalog.new(api: :operations).recording_schema(
      relationship.child_type,
      output_keys: relationship.output_keys,
      field_schemas: relationship.output_schema
    )
  end

  def endpoint_schema(name, api)
    schema = RecordingStudioApi.lookup(api: api, endpoint: name).output_schema
    assert schema, name
    schema
  end

  def document_schema(api, title, status)
    operation = operation_titled(RecordingStudioApi.openapi_document(api: api), title)
    operation.dig(:responses, status, "content", "application/json", "schema")
  end

  def operation_titled(document, title)
    document.fetch(:paths).each_value do |verbs|
      verbs.each do |verb, operation|
        next if verb.to_s == "parameters"
        next unless operation.is_a?(Hash) && operation[:title] == title

        return operation
      end
    end
    flunk "missing #{title}"
  end
end
