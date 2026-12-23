# frozen_string_literal: true

require "test_helper"
require "devise/test/integration_helpers"

class SupportNotificationSettingsTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    load Rails.root.join("db/seeds.rb")
    @admin = User.find_by!(email: "admin@admin.com")
    @customer = create_support_user!(
      email: "settings-customer-#{SecureRandom.hex(4)}@example.com",
      password: "Password",
      first_name: "Casey",
      last_name: "Patron",
      time_zone: "UTC"
    )
  end

  test "an admin sees Support messages with the Admin badge under Messages" do
    sign_in @admin
    get "/recording_studio_notifications/settings"

    assert_response :success
    assert_includes response.body, "Support messages"
    assert_includes response.body, "Admin"
    assert_includes response.body, "Messages"
  end

  test "a customer does not see Support messages in notification settings" do
    sign_in @customer
    get "/recording_studio_notifications/settings"

    assert_response :success
    refute_includes response.body, "Support messages"
    assert_includes response.body, "Your messages"
  end

  test "the support message center files support_message_received for the support team" do
    ticket = RecordingStudioSupport::Tickets.open!(
      actor: @customer,
      subject: "Need a look",
      body: "Need a look."
    )
    group = RecordingStudioSupport::Tickets.group_recording_for(ticket)
    clear_ticket_notice_jobs

    deliver_ticket_notices do
      RecordingStudioMessages.send_message(
        group_recording: group,
        body: "Happy to help.",
        actor: @admin
      )
    end

    customer_notice = RecordingStudioNotifications::Notification.where(
      recipient: @customer,
      notification_type: "message_received_personal"
    ).order(:created_at).last
    assert_equal "message_received_personal", customer_notice.notification_type

    deliver_ticket_notices do
      RecordingStudioMessages.send_message(
        group_recording: group,
        body: "Still stuck.",
        actor: @customer
      )
    end

    team_notice = RecordingStudioNotifications::Notification.where(
      recipient: @admin,
      notification_type: "support_message_received"
    ).order(:created_at).last
    assert_equal "support_message_received", team_notice.notification_type
    assert_equal 0, RecordingStudioNotifications::Notification.where(
      recipient: @admin,
      notification_type: "message_received"
    ).count
  end
end
