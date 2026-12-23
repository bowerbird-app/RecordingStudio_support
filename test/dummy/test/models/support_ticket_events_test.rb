# frozen_string_literal: true

require "test_helper"
require "minitest/mock"

class SupportTicketEventsTest < ActiveSupport::TestCase
  setup do
    @patron = create_support_user!(
      email: "ticket-events-#{SecureRandom.hex(4)}@example.com",
      password: "Password",
      first_name: "Casey",
      last_name: "Patron",
      time_zone: "UTC"
    )
    @support_user = create_support_user!(
      email: "ticket-events-support-#{SecureRandom.hex(4)}@example.com",
      password: "Password",
      first_name: "Sam",
      last_name: "Support team",
      time_zone: "UTC"
    )
    Current.actor = @support_user
    admin_support_tree(@support_user)
  end

  teardown do
    Current.actor = nil
  end

  test "opening a ticket records a created event for the actor" do
    ticket = open_ticket!
    event = created_event(ticket)

    assert_equal "created", event.action
    assert_equal @patron, event.actor
    assert_nil event.previous_recordable
    assert_equal ticket, event.recordable
  end

  test "status and priority changes record an updated event with the diff" do
    ticket = open_ticket!
    original = ticket

    status_recording = nil
    assert_difference -> { RecordingStudioSupport::Tickets.recording_for!(ticket).events.count }, 1 do
      status_recording = RecordingStudioSupport::Tickets.update!(ticket, actor: @support_user, status: :resolved)
    end
    status_event = latest_event(status_recording)
    assert_equal "updated", status_event.action
    assert_equal @support_user, status_event.actor
    assert_equal original, status_event.previous_recordable
    assert_equal({ "status" => %w[open resolved] }, status_event.metadata["changes"])

    priority_recording = nil
    assert_difference -> { status_recording.events.count }, 1 do
      priority_recording = RecordingStudioSupport::Tickets.update!(
        status_recording, actor: @support_user, priority: :high
      )
    end
    priority_event = latest_event(priority_recording)
    assert_equal @support_user, priority_event.actor
    assert_equal status_recording.recordable, priority_event.previous_recordable
    assert_equal({ "priority" => %w[normal high] }, priority_event.metadata["changes"])
  end

  test "an unchanged update does not record an event" do
    ticket = open_ticket!
    recording = RecordingStudioSupport::Tickets.recording_for!(ticket)

    assert_no_difference -> { recording.events.count } do
      RecordingStudioSupport::Tickets.update!(recording, actor: @support_user, status: :open, priority: :normal)
    end
  end

  test "update metadata keeps caller keys and lets changes win" do
    ticket = open_ticket!
    recording = RecordingStudioSupport::Tickets.update!(
      ticket,
      actor: @support_user,
      status: :resolved,
      metadata: { "message_id" => "note-1", "changes" => "ignored" }
    )
    event = latest_event(recording)

    assert_equal({ "status" => %w[open resolved] }, event.metadata["changes"])
    assert_equal "note-1", event.metadata["message_id"]
  end

  test "one update can record several fields on a single event" do
    ticket = open_ticket!
    recording = RecordingStudioSupport::Tickets.recording_for!(ticket)

    assert_difference -> { recording.events.count }, 1 do
      recording = RecordingStudioSupport::Tickets.update!(
        recording,
        actor: @support_user,
        status: :resolved,
        priority: :high
      )
    end

    assert_equal(
      {
        "status" => %w[open resolved],
        "priority" => %w[normal high]
      },
      latest_event(recording).metadata["changes"]
    )
  end

  test "find bang resolves the recording and older snapshots until the ticket is trashed" do
    ticket = open_ticket!
    recording = RecordingStudioSupport::Tickets.recording_for!(ticket)
    first_id = ticket.id
    second = RecordingStudioSupport::Tickets.update!(recording, actor: @support_user, priority: :high)
    second_id = second.recordable.id
    third = RecordingStudioSupport::Tickets.update!(second, actor: @support_user, status: :resolved)
    current = third.recordable

    [recording.id, first_id, second_id, current.id].each do |id|
      assert_equal current.id, RecordingStudioSupport::Tickets.find!(id).id
    end

    third.update!(trashed_at: Time.current)

    [recording.id, first_id, second_id, current.id].each do |id|
      assert_raises(ActiveRecord::RecordNotFound) { RecordingStudioSupport::Tickets.find!(id) }
    end
  end

  test "a customer message reopens a resolved ticket under a host write policy" do
    ticket = open_ticket!
    recording = RecordingStudioSupport::Tickets.update!(ticket, actor: @support_user, status: :resolved)
    group = RecordingStudioSupport::Tickets.group_recording_for(recording.recordable)
    refute RecordingStudioAccessible.authorized?(
      actor: @patron,
      recording: RecordingStudioSupport::Tickets.recording_for!(recording.recordable),
      role: :edit
    )

    message = nil
    with_strict_write_policy do
      message = RecordingStudioMessages.send_message(
        group_recording: group,
        body: "Still broken on my side.",
        actor: @patron
      )
    end

    current = RecordingStudioSupport::Tickets.find!(ticket.id)
    event = latest_event(RecordingStudioSupport::Tickets.recording_for!(current))
    assert_equal "open", current.status
    assert_nil current.resolved_at
    assert_equal "updated", event.action
    assert_reopen_writer event
    assert_reopen_cause event, message_recording: message, group_recording: group
    assert_equal({ "status" => %w[resolved open] }, event.metadata["changes"])
  end

  test "a customer message reopens a resolved ticket through update" do
    ticket = open_ticket!
    recording = RecordingStudioSupport::Tickets.update!(ticket, actor: @support_user, status: :resolved)
    group = RecordingStudioSupport::Tickets.group_recording_for(recording.recordable)
    assert_not_nil recording.recordable.resolved_at

    provision_operations_client!
    message = RecordingStudioMessages.send_message(
      group_recording: group,
      body: "Still broken on my side.",
      actor: @patron
    )

    current = RecordingStudioSupport::Tickets.find!(ticket.id)
    event = latest_event(RecordingStudioSupport::Tickets.recording_for!(current))
    assert_equal "open", current.status
    assert_nil current.resolved_at
    assert_equal "updated", event.action
    assert_reopen_writer event
    assert_edit_holders_prefer_a_person current
    assert_reopen_cause event, message_recording: message, group_recording: group
    assert_equal({ "status" => %w[resolved open] }, event.metadata["changes"])
  end

  test "a non-message record does not reopen a resolved ticket" do
    ticket = open_ticket!
    recording = RecordingStudioSupport::Tickets.update!(ticket, actor: @support_user, status: :resolved)
    group = RecordingStudioSupport::Tickets.group_recording_for(recording.recordable)
    other_record = Struct.new(:action, :recordable_type, :recording, :actor).new(
      "created",
      "RecordingStudioSupport::SupportTicket",
      Struct.new(:parent_recording).new(group),
      @patron
    )

    RecordingStudioSupport::Messages::ReopenOnCustomerMessage.call(other_record)
    RecordingStudioSupport::Tickets.update!(recording, actor: @patron, priority: :high)

    current = RecordingStudioSupport::Tickets.find!(ticket.id)
    assert_equal "resolved", current.status
    assert_equal "high", current.priority
    assert_not_nil current.resolved_at
  end

  test "a customer message does not reopen when no support-team person can edit" do
    ticket = open_ticket!
    RecordingStudioSupport::Tickets.update!(ticket, actor: @support_user, status: :resolved)
    group = RecordingStudioSupport::Tickets.group_recording_for(ticket)
    client = RecordingStudioApi::ApiClient.new
    grant = Struct.new(:actor).new(client)
    log = StringIO.new
    previous_logger = Rails.logger
    Rails.logger = ActiveSupport::Logger.new(log)

    begin
      reopener = RecordingStudioSupport::Tickets::ReopenFromCustomerMessage.new(
        group_recording: group,
        actor: @patron
      )
      reopener.stub(:edit_holders, [grant]) { reopener.call }
    ensure
      Rails.logger = previous_logger
    end

    current = RecordingStudioSupport::Tickets.find!(ticket.id)
    assert_equal "resolved", current.status
    assert_not_nil current.resolved_at
    assert_includes log.string, "no support-team person"
  end

  test "a support team message does not reopen a resolved ticket" do
    ticket = open_ticket!
    RecordingStudioSupport::Tickets.update!(ticket, actor: @support_user, status: :resolved)
    group = RecordingStudioSupport::Tickets.group_recording_for(ticket)

    RecordingStudioMessages.send_message(
      group_recording: group,
      body: "Closing this out.",
      actor: @support_user
    )

    current = RecordingStudioSupport::Tickets.find!(ticket.id)
    assert_equal "resolved", current.status
    assert_not_nil current.resolved_at
  end

  test "a second ticket on the same group is rejected" do
    ticket = open_ticket!
    recording = RecordingStudioSupport::Tickets.recording_for!(ticket)
    opener = RecordingStudioSupport::Tickets::Open.new(
      actor: @patron,
      subject: "Second ticket",
      body: "This thread already has one."
    )

    error = assert_raises(RecordingStudioSupport::Tickets::AlreadyExists) do
      opener.send(:create_group!, recording)
    end

    assert_equal "This conversation already has a chat.", error.message
    assert_equal recording.id, RecordingStudioSupport::Tickets.recording_for!(ticket).id
  end

  test "a trashed ticket allows a second ticket on the thread" do
    ticket = open_ticket!
    RecordingStudioSupport::Tickets.recording_for!(ticket).update!(trashed_at: Time.current)
    second = RecordingStudioSupport::Tickets.open!(
      actor: @patron,
      subject: "Second ticket #{SecureRandom.hex(4)}",
      body: "The first one is gone."
    )

    assert_not_equal ticket.id, second.id
    assert RecordingStudioSupport::Tickets.group_recording_for(second)
    assert_nil RecordingStudioSupport::Tickets.group_recording_for(ticket)
  end

  private

  def open_ticket!
    RecordingStudioSupport::Tickets.open!(
      actor: @patron,
      subject: "Export failed #{SecureRandom.hex(4)}",
      body: "Export dies at 80%."
    )
  end

  def created_event(ticket)
    RecordingStudioSupport::Tickets.recording_for!(ticket).events.find_by!(action: "created")
  end

  def latest_event(recording)
    recording.events.order(occurred_at: :desc, created_at: :desc).first
  end

  def assert_reopen_writer(event)
    refute_equal @patron, event.actor
    assert RecordingStudioSupport::Api::Access.person?(event.actor)
    assert RecordingStudioSupport::Messages.support_team_actor?(event.actor)
  end

  def provision_operations_client!
    admin = RecordingStudio::Recording.kept.find_by!(
      recordable: AdminRoot.find_by!(name: "Admin")
    )
    result = RecordingStudioApi::Services::ProvisionApiClient.call(
      access_point_recording: admin,
      manager_actor: @support_user,
      role: :edit,
      name: "Ticket events #{SecureRandom.hex(4)}"
    )
    raise result.error unless result.success?
  end

  def assert_edit_holders_prefer_a_person(ticket)
    recording = RecordingStudioSupport::Tickets.ticket_recording_for(ticket)
    holders = RecordingStudioSupport::Tickets::ReopenFromCustomerMessage.new(
      group_recording: RecordingStudioSupport::Tickets.group_recording_for(ticket),
      actor: @patron
    ).edit_holders(recording)

    assert holders.map(&:actor).any?(RecordingStudioApi::ApiClient)
    assert_kind_of RecordingStudioApi::ApiClient, holders.first.actor
  end

  def assert_reopen_cause(event, message_recording:, group_recording:)
    assert_equal @patron, event.impersonator
    assert_equal message_recording.id.to_s, event.metadata["message_id"].to_s
    assert_equal group_recording.id.to_s, event.metadata["message_group_id"].to_s
  end
end
