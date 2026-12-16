# frozen_string_literal: true

require "test_helper"

class ApiTest < Minitest::Test
  def test_registration_is_a_noop_without_recording_studio_api
    refute Object.const_defined?(:RecordingStudioApi, false)
    assert_nil RecordingStudioSupport::Api.register!
  end

  def test_support_types_are_center_section_and_page
    assert_equal "RecordingStudioSupport::SupportCenter", RecordingStudioSupport::Api::CENTER_TYPE
    assert_equal "RecordingStudioSupport::SupportSection", RecordingStudioSupport::Api::SECTION_TYPE
    assert_equal "RecordingStudioSupport::SupportPage", RecordingStudioSupport::Api::PAGE_TYPE
    assert RecordingStudioSupport::Api.support_type?("RecordingStudioSupport::SupportCenter")
    assert RecordingStudioSupport::Api.support_type?("RecordingStudioSupport::SupportPage")
    refute RecordingStudioSupport::Api.support_type?("Workspace")
  end

  def test_write_handlers_use_pages_and_sections_helpers
    create = File.read(File.expand_path("../lib/recording_studio_support/api/create.rb", __dir__))
    update = File.read(File.expand_path("../lib/recording_studio_support/api/update.rb", __dir__))
    destroy = File.read(File.expand_path("../lib/recording_studio_support/api/destroy.rb", __dir__))
    move = File.read(File.expand_path("../lib/recording_studio_support/api/move.rb", __dir__))
    access = File.read(File.expand_path("../lib/recording_studio_support/api/access.rb", __dir__))

    create_center = File.read(File.expand_path("../lib/recording_studio_support/api/create_center.rb", __dir__))
    assert_includes create_center, "SupportCenters.create!"
    assert_includes create_center, "InvalidParent"
    assert_includes create_center, "raise_invalid_parent_input!"
    lookup = File.read(File.expand_path("../lib/recording_studio_support/api/lookup.rb", __dir__))
    assert_includes lookup, "assert_parent_allowed!"
    assert_includes lookup, "def kept_recording!"
    assert_includes create, "Sections.create!"
    assert_includes create, "Pages.create!"
    assert_includes create, "InvalidActionInputError"
    assert_includes create, "Help sections belong under Support."
    assert_includes create, "InvalidParent"
    assert_includes create, "Lookup.kept_recording!"
    refute_includes create, "Lookup.section!"
    pages = File.read(File.expand_path("../lib/recording_studio_support/pages.rb", __dir__))
    sections = File.read(File.expand_path("../lib/recording_studio_support/sections.rb", __dir__))
    assert_includes pages, "actor: actor"
    assert_includes sections, "actor: actor"
    centers = File.read(File.expand_path("../lib/recording_studio_support/support_centers.rb", __dir__))
    assert_includes centers, "parent_recording.record(SupportCenter, actor: actor)"
    assert_includes update, "Sections.revise!"
    assert_includes update, "Pages.revise!"
    assert_includes update, "Lookup.routed!"
    refute_includes update, "Lookup.page!"
    refute_includes update, "Recording.find"
    assert_includes destroy, "Sections.trash!"
    assert_includes destroy, "Pages.trash!"
    assert_includes destroy, "Lookup.routed!"
    refute_includes destroy, "include_trashed: true"
    assert_includes move, "Pages.move!"
    assert_includes move, "Lookup.routed!"
    assert_includes move, "ScopedRecording.find!"
    assert_includes move, "destination_id"
    assert_includes move, "new_parent_id"
    assert_includes access, "authorize_edit!"
    pages = File.read(File.expand_path("../lib/recording_studio_support/pages.rb", __dir__))
    assert_includes pages, "recording.move_to!(new_parent: parent_recording, actor: resolved)"
    refute_includes create, "Recording.create!"
    refute_includes update, "Recording.create!"
    refute_includes destroy, "recording.destroy!"
    refute_includes move, "RecordingStudio::Recording.find_by"
  end

  def test_writes_authorize_admin_root_edit
    access = File.read(File.expand_path("../lib/recording_studio_support/api/access.rb", __dir__))
    create = File.read(File.expand_path("../lib/recording_studio_support/api/create.rb", __dir__))
    move = File.read(File.expand_path("../lib/recording_studio_support/api/move.rb", __dir__))

    assert_includes access, "admin_root_recording"
    assert_includes access, "RecordingStudioAccessible.authorized?"
    assert_includes access, "authorized_on_admin_root?(context, :edit)"
    assert_includes access, "grant.authorize!(recording: admin_root_recording, role: :edit)"
    assert_includes access, "deny! if grant.blank?"
    assert_includes access, "deny! unless can_edit?(context)"
    assert_includes create, "Access.authorize_edit!"
    assert_includes create, "TicketAccess.invalid_input!"
    assert_includes create, "ActiveRecord::RecordInvalid"
    assert_includes File.read(File.expand_path("../lib/recording_studio_support/api/update.rb", __dir__)),
                    "TicketAccess.invalid_input!"
    assert_includes move, "Access.authorize_edit!"
    refute_includes access, "user.admin?"
  end

  def test_engine_registers_handlers_not_prepends
    engine = File.read(File.expand_path("../lib/recording_studio_support/engine.rb", __dir__))
    registration = File.read(File.expand_path("../lib/recording_studio_support/api/registration.rb", __dir__))
    api = File.read(File.expand_path("../lib/recording_studio_support/api.rb", __dir__))

    assert_includes engine, 'initializer "recording_studio_support.api"'
    assert_includes engine, "RecordingStudioSupport::Api.register!"
    prepares = File.read(File.expand_path("../lib/recording_studio_support/engine/runtime_prepares.rb", __dir__))
    assert_includes prepares, 'initializer "recording_studio_support.publishable_helpers"'
    assert_includes prepares, "RecordingStudioPublishable::PublishedController.helper"
    assert_includes prepares, 'initializer "recording_studio_support.metrics"'
    assert_includes prepares, "RecordingStudioSupport::Metrics.register!"
    refute_includes engine, "RecordingStudioMetrics::Api.register!"
    assert_includes api, "SUPPORT_OPENAPI = { tags: [\"Support\"], tag: { group: \"Support\" } }"
    assert_includes api, "PUBLIC_PAGE_TAG = \"Support Pages\""
    assert_includes api, "PUBLIC_TICKET_TAG = \"Support Ticket\""
    assert_includes registration, "RecordingStudioApi.register_recordable_type_api"
    assert_includes registration, "register_resource_handler"
    assert_includes registration, "api: :public"
    assert_includes registration, "api: OPERATIONS_API"
    refute_includes api, "prepend"
    refute_includes api, "wrap("
    refute File.exist?(File.expand_path("../lib/recording_studio_support/api/intercept.rb", __dir__))
    refute File.exist?(File.expand_path("../lib/recording_studio_support/api/controller_ext.rb", __dir__))
    refute File.exist?(File.expand_path("../lib/recording_studio_support/api/search_limit.rb", __dir__))
    refute_includes registration, "register_endpoint"
    assert_includes api, "Search.register!"
    operations_registration = registration[/def register_operations!.*?^      end/m]
    assert_includes registration, "auto_capability_actions: (api == :public ? false : nil)"
    refute_includes operations_registration, "auto_capability_actions"
    search = File.read(File.expand_path("../lib/recording_studio_support/api/search.rb", __dir__))
    assert_includes search, "register_endpoint"
    assert_includes search, "path: PATH"
    assert_includes search, 'PATH = "support_page_search"'
    assert_includes search, 'TITLE = "Search support pages"'
    assert_includes search, "PUBLIC_PAGE_TAG"
    assert_includes search, "customer_visible_pages"
    assert_includes registration, "ADMIN_NESTED_PAGE_OPERATIONS = (READ_OPERATIONS + WRITE_OPERATIONS)"
    assert_includes registration, "ADMIN_PAGE_OPERATIONS = (READ_OPERATIONS + WRITE_OPERATIONS)"
    assert_includes registration, "operations: ADMIN_PAGE_OPERATIONS"
    assert_includes registration, "operations: PUBLIC_PAGE_OPERATIONS"
    assert_includes api, "types: [SECTION_TYPE, PAGE_TYPE]"
    refute_includes api, "types: [SECTION_TYPE, PAGE_TYPE, CENTER_TYPE]"
    assert_includes registration, "CenterType.register!"
    assert_includes api, "TicketType.register!"
    assert_includes api, "TicketMessages.register!"
    assert_includes engine, "RecordingStudioSupport::McpCopy.register!"
    assert_includes registration, "handler: Show, owns_scoping: true"
    assert_includes registration, "handler: CreateCenter"
    ticket_type = File.read(File.expand_path("../lib/recording_studio_support/api/ticket_type.rb", __dir__))
    assert_includes ticket_type, "api: :public"
    assert_includes ticket_type, "auto_capability_actions"
    assert_includes ticket_type, "handler: TicketOpen"
    assert File.exist?(File.expand_path("../lib/recording_studio_support/api/ticket_open.rb", __dir__))
    refute_includes registration, "handler: Update, owns_scoping: true"
    refute_includes registration, "handler: Destroy, owns_scoping: true"
    refute_includes registration, "handler: Move, owns_scoping: true"
    refute_includes registration, "handler: Publish, owns_scoping: true"
    center_type = File.read(File.expand_path("../lib/recording_studio_support/api/center_type.rb", __dir__))
    assert_includes center_type, "CENTER_TYPE"
    assert_includes center_type, "handler: ShowCenter"
  end

  def test_lib_and_app_do_not_prepend_other_gems
    hits = Dir.glob(File.expand_path("../{lib,app}/**/*.rb", __dir__)).flat_map do |path|
      File.readlines(path).each_with_index.filter_map do |line, index|
        next unless line.match?(/\b(prepend|class_eval|module_eval)\b/)
        next unless line.match?(/RecordingStudioApi|RecordingStudioMoveable|Moveable/)

        "#{path}:#{index + 1}:#{line.strip}"
      end
    end

    assert_empty hits, hits.join("\n")
  end

  def test_page_index_uses_pages_search
    index = File.read(File.expand_path("../lib/recording_studio_support/api/index.rb", __dir__))

    assert_includes index, "Pages.for_root"
    assert_includes index, "Sections.public_index(query: search_term)"
    refute_includes index, "SearchLimit"
    refute_includes index, "InstantSearch"
  end

  def test_route_handlers_read_the_scoped_recording
    ticket_update = File.read(File.expand_path("../lib/recording_studio_support/api/ticket_update.rb", __dir__))
    ticket_close = File.read(File.expand_path("../lib/recording_studio_support/api/ticket_close.rb", __dir__))
    ticket_show = File.read(File.expand_path("../lib/recording_studio_support/api/ticket_show.rb", __dir__))
    ticket_index = File.read(File.expand_path("../lib/recording_studio_support/api/ticket_index.rb", __dir__))
    ticket_access = File.read(File.expand_path("../lib/recording_studio_support/api/ticket_access.rb", __dir__))
    ticket_messages = File.read(File.expand_path("../lib/recording_studio_support/api/ticket_messages.rb", __dir__))
    ticket_messages_list = File.read(
      File.expand_path("../lib/recording_studio_support/api/ticket_messages/list.rb", __dir__)
    )
    ticket_messages_unread = File.read(
      File.expand_path("../lib/recording_studio_support/api/ticket_messages/unread_count.rb", __dir__)
    )
    show = File.read(File.expand_path("../lib/recording_studio_support/api/show.rb", __dir__))
    publish = File.read(File.expand_path("../lib/recording_studio_support/api/publishable_transition.rb", __dir__))

    assert_includes ticket_update, "TicketAccess.authorize_support_team!"
    assert_includes ticket_close, "TicketAccess.authorize_support_team!"
    assert_includes ticket_access, "access_grant.authorize!(recording: center, role: :edit)"
    assert_includes ticket_update, "TicketAccess.find_recording!"
    refute_includes ticket_update, "Lookup.routed!"
    refute_includes ticket_show, "Lookup.routed!"
    assert_includes ticket_show, "TicketAccess.find_recording!"
    assert_includes ticket_show, "TicketAccess.authorize_read!"
    assert_includes ticket_index, "TicketAccess.authorize_read!"
    assert_includes ticket_access, "def authorize_read!(context)"
    refute_includes ticket_messages, "def authorize_read!"
    assert_includes ticket_messages_list, "TicketAccess.authorize_read!"
    assert_includes ticket_messages_unread, "TicketAccess.authorize_read!"
    refute_includes ticket_index, "Access.authorize_support_team_view!"
    refute_includes ticket_show, "Access.authorize_support_team_view!"
    refute_includes ticket_messages, "Access.authorize_support_team_view!"
    assert_includes show, "SupportCenters.current"
    assert_includes show, "Pages.kept_pages_for_center"
    assert_includes publish, "Lookup.routed!"
    refute_includes publish, "Lookup.page!"
  end

  def test_gemspec_requires_recording_studio_api_1_31
    gemspec = File.read(File.expand_path("../recording_studio_support.gemspec", __dir__))
    requirement = Gem::Requirement.new(">= 1.31.0", "< 2.0")

    assert_includes gemspec, 'spec.add_dependency "recording_studio_api", ">= 1.31.0", "< 2.0"'
    assert requirement.satisfied_by?(Gem::Version.new("1.31.0"))
    refute requirement.satisfied_by?(Gem::Version.new("1.30.0"))
    refute requirement.satisfied_by?(Gem::Version.new("2.0.0"))
  end
end
