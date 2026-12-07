# frozen_string_literal: true

require "test_helper"

class SupportTicketTest < Minitest::Test
  def test_status_and_priority_enums_in_model_source
    source = File.read(
      File.expand_path("../app/models/recording_studio_support/support_ticket.rb", __dir__)
    )

    assert_includes source, "open"
    refute_includes source, "waiting_on_customer"
    refute_includes source, "waiting_on_support"
    assert_includes source, "resolved"
    assert_match(/STATUSES = %w\[\s*open\s*resolved\s*\]/m, source)
    assert_includes source, "low"
    assert_includes source, "normal"
    assert_includes source, "high"
  end

  def test_model_is_a_support_center_recordable
    source = File.read(
      File.expand_path("../app/models/recording_studio_support/support_ticket.rb", __dir__)
    )

    assert_includes source, 'label: "Support ticket"'
    assert_includes source, "root: false"
    assert_includes source, 'allowed_parent_types: ["RecordingStudioSupport::SupportCenter"]'
    assert_includes source, "validates :subject, presence: true"
    assert_includes source, "def sync_resolved_at"
    refute_includes source, "message_group_id"
    refute_includes source, "def message_group_recording"
  end

  def test_ticket_migrations_do_not_use_message_group_id
    create = File.read(
      File.expand_path("../db/migrate/20260925030000_create_recording_studio_support_tickets.rb", __dir__)
    )
    drop = Dir.glob(File.expand_path("../db/migrate/*drop_message_group*", __dir__))

    assert_empty drop
    assert_includes create, "create_table :recording_studio_support_tickets"
    refute_includes create, "message_group_id"
    assert_includes create, 't.string :status, null: false, default: "open"'
    assert_includes create, 't.string :priority, null: false, default: "normal"'
    assert_includes create, "t.string :subject, null: false"
    assert_includes create, "t.datetime :resolved_at"
  end

  def test_open_posts_the_first_message_after_the_ticket_commits
    source = File.read(File.expand_path("../lib/recording_studio_support/tickets/open.rb", __dir__))

    assert_includes source, "ticket_recording, group = persist_ticket_conversation!"
    assert_includes source, "post_initial_message!(group)"
    assert_includes source, "def persist_ticket_conversation!"
    persist = source[(source.index("def persist_ticket_conversation!")..(source.index("def create_ticket!") - 1))]
    assert_includes persist, "SupportTicket.transaction"
    assert_includes persist, "create_ticket!"
    assert_includes persist, "create_group!"
    refute_includes persist, "post_initial_message!"
    refute_includes persist, "send_message"
  end

  def test_public_member_lookup_checks_one_conversation
    tickets = File.read(File.expand_path("../lib/recording_studio_support/tickets.rb", __dir__))
    access = File.read(File.expand_path("../lib/recording_studio_support/api/ticket_access.rb", __dir__))
    messages = File.read(File.expand_path("../lib/recording_studio_support/api/ticket_messages.rb", __dir__))

    assert_includes tickets, "def visible_to?(actor, ticket)"
    assert_includes tickets, "RecordingStudioAccessible.authorized?"
    assert_includes tickets, "opened_by?(actor, ticket)"
    refute_includes access, "Tickets.for_actor(person).exists?"
    assert_includes access, "Tickets.visible_to?(actor(context), ticket)"
    assert_includes messages, "authorize_conversation!(context, group) if Access.operations_api?(context)"
  end

  def test_tickets_module_exposes_open
    assert_respond_to RecordingStudioSupport::Tickets, :open!
    assert defined?(RecordingStudioSupport::Tickets::Open)
    assert defined?(RecordingStudioSupport::Tickets::ReopenFromCustomerMessage)
    reopen = File.read(
      File.expand_path("../lib/recording_studio_support/tickets/reopen_from_customer_message.rb", __dir__)
    )
    assert_includes reopen, "Tickets.update!"
    assert_includes reopen, "Messages.support_team_actor?"
    assert_includes reopen, "def edit_holders(recording)"
    assert_includes reopen, "RecordingStudioAccessible.actors_with_access"
    assert_includes reopen, "Api::Access.person?"
    assert_includes reopen, "people.find { |actor| Messages.support_team_actor?(actor) }"
    assert_match(
      /select \{ \|actor\| Api::Access\.person\?\(actor\) \}\n\s*people\.find/,
      reopen
    )
    refute_includes reopen, "staff.presence || editors"
    refute_includes reopen, "preferred.first"
    assert_includes reopen, "Rails.logger.warn"
    assert_includes reopen, "impersonator: @actor"
    assert_includes reopen, '"message_id"'
    assert_includes reopen, '"message_group_id"'
    assert_includes reopen, 'status.to_s == "resolved"'
  end

  def test_current_ticket_join_is_built_when_called
    source = File.read(File.expand_path("../lib/recording_studio_support/tickets.rb", __dir__))

    assert_includes source, "def current_join_sql"
    assert_includes source, "quote_table_name"
    assert_includes source, "RecordingStudio.kept_sql"
    refute_includes source, "recording_studio_trashable_kept_sql"
    refute_includes source, "CURRENT_JOIN"
  end
end
