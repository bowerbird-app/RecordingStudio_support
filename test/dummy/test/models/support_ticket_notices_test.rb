# frozen_string_literal: true

require "test_helper"

class SupportTicketNoticesTest < ActiveSupport::TestCase
  setup do
    load Rails.root.join("db/seeds.rb")
    @center = RecordingStudioSupport::SupportCenters.current!
    @staff_a = User.find_by!(email: "admin@admin.com")
    @staff_b = create_support_user!(
      email: "staff-b-#{SecureRandom.hex(4)}@example.com",
      password: "Password",
      first_name: "Bea",
      last_name: "Staff",
      time_zone: "UTC"
    )
    grant_center_access!(@center, @staff_b)
    @patron = create_support_user!(
      email: "notice-patron-#{SecureRandom.hex(4)}@example.com",
      password: "Password",
      first_name: "Casey",
      last_name: "Patron",
      time_zone: "UTC"
    )
    clear_ticket_notice_jobs
  end

  test "a support team opener is not seated until a later reply" do
    ticket = RecordingStudioSupport::Tickets.open!(
      actor: @staff_a,
      subject: "Opened by staff",
      body: "I opened this."
    )
    group = RecordingStudioSupport::Tickets.group_recording_for(ticket)

    assert_empty direct_access_roles(group, @staff_a)
    assert_empty RecordingStudioAccessible.access_recordings_for(group)

    deliver_ticket_notices do
      RecordingStudioMessages.send_message(
        group_recording: group,
        body: "Following up.",
        actor: @staff_a
      )
    end

    assert_equal [ "edit" ], direct_access_roles(group.reload, @staff_a)
  end

  test "ticket notices follow joined staff and skip the sender" do
    ticket = RecordingStudioSupport::Tickets.open!(
      actor: @patron,
      subject: "Crop export failed",
      body: "Export dies at 80%."
    )
    group = RecordingStudioSupport::Tickets.group_recording_for(ticket)
    assert_empty direct_access_roles(group, @staff_a)
    assert_empty direct_access_roles(group, @staff_b)

    assert_no_difference -> { message_received_for(@staff_a).count } do
      assert_no_difference -> { message_received_for(@staff_b).count } do
        deliver_ticket_notices
      end
    end

    assert_difference -> { message_received_for(@patron).count }, +1 do
      assert_no_difference -> { message_received_for(@staff_a).count } do
        deliver_ticket_notices do
          RecordingStudioMessages.send_message(
            group_recording: group,
            body: "Staff A is on it.",
            actor: @staff_a
          )
        end
      end
    end
    assert_equal [ "edit" ], direct_access_roles(group.reload, @staff_a)

    assert_difference -> { message_received_for(@staff_a).count }, +1 do
      assert_no_difference -> { message_received_for(@staff_b).count } do
        assert_no_difference -> { message_received_for(@patron).count } do
          deliver_ticket_notices do
            RecordingStudioMessages.send_message(
              group_recording: group,
              body: "Still stuck.",
              actor: @patron
            )
          end
        end
      end
    end
    notice = message_received_for(@staff_a).order(:created_at).last
    assert_equal "support_message_received", notice.notification_type
    assert_equal 1, RecordingStudioAccessible.access_recordings_for_actor(
      recording: group.reload,
      actor: @patron
    ).size

    assert_difference -> { message_received_for(@patron).count }, +1 do
      assert_difference -> { message_received_for(@staff_a).count }, +1 do
        assert_no_difference -> { message_received_for(@staff_b).count } do
          deliver_ticket_notices do
            RecordingStudioMessages.send_message(
              group_recording: group,
              body: "Staff B joining.",
              actor: @staff_b
            )
          end
        end
      end
    end
    assert_equal [ "edit" ], direct_access_roles(group.reload, @staff_b)

    assert_difference -> { message_received_for(@staff_a).count }, +1 do
      assert_difference -> { message_received_for(@staff_b).count }, +1 do
        assert_no_difference -> { message_received_for(@patron).count } do
          deliver_ticket_notices do
            RecordingStudioMessages.send_message(
              group_recording: group,
              body: "Thanks both.",
              actor: @patron
            )
          end
        end
      end
    end

    grants_before = RecordingStudioAccessible.access_recordings_for_actor(
      recording: group,
      actor: @staff_a
    ).size
    deliver_ticket_notices do
      RecordingStudioMessages.send_message(
        group_recording: group,
        body: "Staff A again.",
        actor: @staff_a
      )
    end
    assert_equal grants_before, RecordingStudioAccessible.access_recordings_for_actor(
      recording: group.reload,
      actor: @staff_a
    ).size
    assert_equal 1, RecordingStudioAccessible.access_recordings_for_actor(
      recording: group,
      actor: @patron
    ).size
  end

  test "a non-ticket support group notifies inherited viewers and does not seat staff" do
    mount = RecordingStudioSupport::Messages.ensure_message_mount(actor: @staff_a)
    group = RecordingStudioMessages.create_group(mount, title: "Not a ticket", actor: @staff_a)
    assert_nil RecordingStudioSupport::Tickets.tickets_by_group_id([group.id])[group.id]
    assert_empty RecordingStudioAccessible.access_recordings_for(group)

    assert_difference -> { message_received_for(@staff_b).count }, +1 do
      assert_no_difference -> { message_received_for(@staff_a).count } do
        assert_no_difference -> { message_received_for(@patron).count } do
          deliver_ticket_notices do
            RecordingStudioMessages.send_message(
              group_recording: group,
              body: "This is not a ticket thread.",
              actor: @staff_a
            )
          end
        end
      end
    end
    assert_empty direct_access_roles(group.reload, @staff_a)
    assert_empty direct_access_roles(group, @staff_b)

    assert_difference -> { message_received_for(@staff_a).count }, +1 do
      assert_no_difference -> { message_received_for(@staff_b).count } do
        deliver_ticket_notices do
          RecordingStudioMessages.send_message(
            group_recording: group,
            body: "Staff B on the untagged thread.",
            actor: @staff_b
          )
        end
      end
    end
    assert_empty direct_access_roles(group.reload, @staff_a)
    assert_empty direct_access_roles(group, @staff_b)
  end

  test "a concurrent double join yields one grant" do
    ticket = RecordingStudioSupport::Tickets.open!(
      actor: @patron,
      subject: "Lock the seat",
      body: "Please sit once."
    )
    group = RecordingStudioSupport::Tickets.group_recording_for(ticket)
    barrier = Queue.new
    errors = []

    threads = 2.times.map do
      Thread.new do
        ActiveRecord::Base.connection_pool.with_connection do
          barrier.pop
          RecordingStudioSupport::Tickets::JoinStaff.call(group:, actor: @staff_a)
        end
      rescue StandardError => e
        errors << e
      end
    end

    2.times { barrier.push(true) }
    threads.each(&:join)

    assert_empty errors.map(&:message)
    assert_equal 1, RecordingStudioAccessible.access_recordings_for_actor(
      recording: group.reload,
      actor: @staff_a
    ).size
  end
end
