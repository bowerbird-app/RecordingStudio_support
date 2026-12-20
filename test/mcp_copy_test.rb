# frozen_string_literal: true

require "test_helper"

class McpCopyTest < Minitest::Test
  PUBLIC_TOOLS = %w[
    list_support_pages
    show_support_page
    list_support_tickets
    show_support_ticket
    open_support_ticket
    search_support_pages
    list_support_ticket_messages
    reply_to_support_ticket
    mark_support_ticket_read
    count_unread_support_tickets
  ].freeze

  OPERATIONS_TOOLS = %w[
    list_support_centers
    show_support_center
    create_support_center
    list_support_sections
    show_support_section
    create_support_section
    update_support_section
    list_support_pages
    show_support_page
    create_support_page
    update_support_page
    destroy_support_page
    list_support_tickets
    show_support_ticket
    update_support_ticket
    close_support_ticket
    move_support_page
    publish_support_page
    unpublish_support_page
    update_support_page_publishing
    reorder_support_section_pages
    move_support_page_position
    list_support_ticket_messages
    reply_to_support_ticket
    mark_support_ticket_read
    count_unread_support_tickets
    support_tickets-open
    support_tickets-oldest_open_age
    support_tickets-by_status
    support_tickets-by_priority
    support_tickets-opened
    support_tickets-avg_time_to_resolve
    support_pages-total
    support_page_views-over_time
  ].freeze

  OPERATIONS_METRICS = %w[
    support_tickets-open
    support_tickets-oldest_open_age
    support_tickets-by_status
    support_tickets-by_priority
    support_tickets-opened
    support_tickets-avg_time_to_resolve
    support_pages-total
    support_page_views-over_time
  ].freeze

  def test_register_is_a_noop_without_recording_studio_mcp
    refute Object.const_defined?(:RecordingStudioMcp, false)
    assert_nil RecordingStudioSupport::McpCopy.register!
  end

  def test_tool_names_split_public_and_operations
    assert_equal PUBLIC_TOOLS, RecordingStudioSupport::McpCopy.tool_names(api: :public)
    assert_equal OPERATIONS_TOOLS, RecordingStudioSupport::McpCopy.tool_names(api: :operations)
    refute_includes RecordingStudioSupport::McpCopy.tool_names(api: :public), "create_support_page"
    refute_includes RecordingStudioSupport::McpCopy.tool_names(api: :public), "destroy_support_page"
    refute_includes RecordingStudioSupport::McpCopy.tool_names(api: :public), "delete_support_page"
    refute_includes RecordingStudioSupport::McpCopy.tool_names(api: :public), "update_support_ticket"
    refute_includes RecordingStudioSupport::McpCopy.tool_names(api: :public), "close_support_ticket"
    refute_includes RecordingStudioSupport::McpCopy.tool_names(api: :public), "reorder_support_section_pages"
    refute_includes RecordingStudioSupport::McpCopy.tool_names(api: :public), "move_support_page_position"
    refute_includes RecordingStudioSupport::McpCopy.tool_names(api: :public), "update_support_page_publishing"
    refute_includes RecordingStudioSupport::McpCopy.tool_names(api: :public), "update_publishable_support_page"
    refute_includes RecordingStudioSupport::McpCopy.tool_names, "trash_support_page"
    refute_includes RecordingStudioSupport::McpCopy.tool_names, "restore_support_page"
    refute_includes RecordingStudioSupport::McpCopy.tool_names, "purge_support_page"
    refute_includes RecordingStudioSupport::McpCopy.tool_names, "grant_support_center_access"
  end

  def test_operations_tool_names_include_support_metric_names
    names = RecordingStudioSupport::McpCopy.tool_names(api: :operations)

    assert_equal RecordingStudioSupport::McpCopy::OPERATIONS_METRIC_NAMES, OPERATIONS_METRICS
    public_names = RecordingStudioSupport::McpCopy.tool_names(api: :public)
    OPERATIONS_METRICS.each do |name|
      assert_includes names, name
      refute_includes public_names, name
    end
  end

  def test_mcp_copy_names_the_thing_and_omits_access_wording
    copy = File.read(File.expand_path("../lib/recording_studio_support/mcp_copy.rb", __dir__))
    type = File.read(File.expand_path("../lib/recording_studio_support/mcp_copy/type_descriptions.rb", __dir__))
    operations_path = "../lib/recording_studio_support/mcp_copy/operation_descriptions.rb"
    operations = File.read(File.expand_path(operations_path, __dir__))
    tickets = File.read(File.expand_path("../lib/recording_studio_support/mcp_copy/ticket_operation_copy.rb", __dir__))
    messages = File.read(File.expand_path("../lib/recording_studio_support/api/ticket_messages/copy.rb", __dir__))
    [type, operations, tickets, messages].each do |text|
      refute_match(/\bAccess(ible)?\b/, text)
      refute_match(/\b(view|edit|admin) grant\b/i, text)
      refute_includes text, "operations token"
      refute_includes text, "public token"
    end
    assert_includes type, "A SupportTicket is a signed-in help request"
    question = "if you have a question. Open a support ticket"
    assert_includes type, question
    assert_equal 1, type.scan(question).size
    refute_includes operations, question
    refute_includes tickets, question
    assert_includes messages, "reopens it"
    tools = File.read(File.expand_path("../lib/recording_studio_support/mcp_copy/registration.rb", __dir__))
    assert_includes copy, "register_tool"
    assert_includes tools, "register_type"
    destroy = RecordingStudioSupport::McpCopy::OperationDescriptions.description_for(
      RecordingStudioSupport::Api::PAGE_TYPE,
      :destroy
    )
    lead = RecordingStudioSupport::McpCopy::OperationDescriptions.lead_for(
      RecordingStudioSupport::Api::PAGE_TYPE,
      :destroy
    )
    output = RecordingStudioSupport::McpCopy::OperationDescriptions.output_for(
      RecordingStudioSupport::Api::PAGE_TYPE,
      :destroy
    )
    assert_includes destroy, "help page"
    assert_includes destroy, "SupportCenter"
    refute_includes destroy, "ops API client with edit"
    refute_includes destroy, "not found"
    assert_equal(
      "Removes a help page from the SupportCenter. That page is an article staff publish for " \
      "people to read. It moves to trash the same way staff delete it on the admin site, so " \
      "it is no longer live. Pass the page recording id.",
      lead
    )
    assert_equal "Returns the help page after it is moved to trash.", output
  end

  def test_update_support_section_asks_for_the_recording_id_once
    update = RecordingStudioSupport::McpCopy::OperationDescriptions.description_for(
      RecordingStudioSupport::Api::SECTION_TYPE,
      :update
    )
    create = RecordingStudioSupport::McpCopy::OperationDescriptions.description_for(
      RecordingStudioSupport::Api::SECTION_TYPE,
      :create
    )
    grouping = "A SupportSection groups help pages under a SupportCenter."

    assert_equal(
      "#{grouping} This tool updates that section. Pass the section recording id. " \
      "Send title or icon at the root, not nested under attributes.",
      update
    )
    assert_equal 1, update.scan(grouping).size
    refute_includes update, "parent_id"
    refute_includes update, "Create it under"
    assert_includes create, grouping
    assert_includes create, "Pass parent_id as the SupportCenter recording id"
  end

  def test_page_body_schema_lists_allowed_tags
    description = RecordingStudioSupport::Body.input_description
    page = RecordingStudioSupport::Api::PAGE_TYPE
    registration = RecordingStudioSupport::McpCopy::Registration

    assert_includes description, "sanitized HTML"
    RecordingStudioSupport::Body::TAGS.each { |tag| assert_includes description, tag }
    %i[create update].each do |verb|
      assert_equal description, registration.tool_input(page, verb).dig("body", :description)
    end
  end

  def test_update_support_page_publishing_is_an_operations_tool
    page = RecordingStudioSupport::Api::PAGE_TYPE
    copy = RecordingStudioSupport::McpCopy
    descriptions = copy::OperationDescriptions

    assert_equal "update_support_page_publishing", copy.tool_name(page, :update_publishable)
    assert_includes copy.tool_names(api: :operations), "update_support_page_publishing"
    refute_includes copy.tool_names(api: :public), "update_support_page_publishing"
    assert_equal "Update support page publishing", descriptions.title_for(page, :update_publishable)
    description = descriptions.description_for(page, :update_publishable)
    assert_includes description, "seo_title"
    assert_includes description, "canonical_url"
    assert_includes description, "social_image_attachment_recording_id"
    assert_includes description, "publish_support_page"
    assert_equal(
      "The support page after the publishing settings change.",
      descriptions.output_for(page, :update_publishable)
    )
  end

  def test_section_page_order_tools_are_named
    section = RecordingStudioSupport::Api::SECTION_TYPE
    copy = RecordingStudioSupport::McpCopy
    descriptions = copy::OperationDescriptions
    names = copy.tool_names(api: :operations)

    assert_equal "reorder_support_section_pages", copy.tool_name(section, :reorder)
    assert_equal "move_support_page_position", copy.tool_name(section, :move_position)
    assert_includes names, "reorder_support_section_pages"
    assert_includes names, "move_support_page_position"
    refute_includes copy.tool_names(api: :public), "reorder_support_section_pages"
    refute_includes copy.tool_names(api: :public), "move_support_page_position"
    assert_includes descriptions.description_for(section, :reorder), "ordered_recording_ids"
    assert_includes descriptions.description_for(section, :move_position), "to_index"
    assert_equal "The support section after its pages are reordered.", descriptions.output_for(section, :reorder)
    assert_equal "The support section after the page moves.", descriptions.output_for(section, :move_position)
  end

  def test_ticket_message_handlers_wrap_messages_services
    list = File.read(File.expand_path("../lib/recording_studio_support/api/ticket_messages/list.rb", __dir__))
    reply = File.read(File.expand_path("../lib/recording_studio_support/api/ticket_messages/reply.rb", __dir__))
    mark_read = File.read(File.expand_path("../lib/recording_studio_support/api/ticket_messages/mark_read.rb", __dir__))
    unread = File.read(File.expand_path("../lib/recording_studio_support/api/ticket_messages/unread_count.rb", __dir__))
    registration = File.read(File.expand_path("../lib/recording_studio_support/api/ticket_messages.rb", __dir__))

    assert_includes list, "RecordingStudioMessages.message_recordings"
    assert_includes reply, "RecordingStudioMessages.send_message"
    assert_includes mark_read, "RecordingStudioMessages.mark_read"
    assert_includes unread, "RecordingStudioMessages.viewable_group_recordings"
    refute_includes registration, "Messages.place"
    refute_includes registration, "preset: :support"
    refute_includes reply, "Tickets.update!"
  end
end
