# frozen_string_literal: true

require "test_helper"
require "recording_studio_notifications/test_helpers"
require_relative "../app/helpers/recording_studio_support/messages_inbox_helper"

class MessagesInboxTest < Minitest::Test
  include RecordingStudioNotifications::TestHelpers

  def test_support_mount_key
    assert_equal :support, RecordingStudioSupport::Messages::SUPPORT_MOUNT_KEY
  end

  def test_one_to_one_user_group_helpers_are_gone
    refute RecordingStudioSupport::Messages.respond_to?(:find_or_create_user_group)
    refute RecordingStudioSupport::Messages.respond_to?(:user_group_on_mount)
    refute RecordingStudioSupport::Messages.respond_to?(:create_user_group!)
  end

  def test_support_config_is_accessible_not_user_admin
    defaults = RecordingStudioSupport::Configuration::DEFAULTS

    assert_equal "AdminRoot", defaults[:parent_root_type]
    refute_includes defaults.keys, :messages_admin_email
    refute_includes defaults.keys, :messages_admin_finder
    source = File.read(File.expand_path("../lib/recording_studio_support/messages/support_team.rb", __dir__))
    refute_includes source, "User.where(admin: true)"
    refute_includes source, "messages_admin_email"
    assert_includes source, "authorized?"
  end

  def test_public_contact_href_defaults_to_help_messages
    configuration = RecordingStudioSupport::Configuration.new

    assert_equal "/help/messages", configuration.public_contact_href
  end

  def test_support_message_received_registers_admin_email_channel
    RecordingStudioMessages.register_integration!
    RecordingStudioSupport::Engine.register_support_message_notification!
    type = RecordingStudioNotifications.notification_types.fetch(
      RecordingStudioSupport::SUPPORT_MESSAGE_RECEIVED_TYPE
    )

    assert_equal :support_message_received, RecordingStudioSupport::SUPPORT_MESSAGE_RECEIVED_TYPE
    assert_equal :admin, type.audience
    assert_equal :messages, type.category
    assert_equal %i[in_app email], type.default_channels
    assert_equal %i[in_app email push], type.available_channels
    refute_includes type.default_channels, :push
    assert_equal :root, type.scope
    assert_equal RecordingStudioMessages::NOTICE_PARAMS, type.params
    assert_equal RecordingStudioMessages::NOTICE_SAMPLE, type.sample_params
    assert_equal "recording_studio.support.notifications.support_message_received.label", type.label_key
    assert_equal "recording_studio.support.notifications.support_message_received.description", type.description_key
    assert_equal "recording_studio.support.notifications.support_message_received.title", type.title_key
    assert_equal "recording_studio.support.notifications.support_message_received.body", type.body_key
    assert_equal "recording_studio.support.notifications.support_message_received.trigger", type.trigger_key

    I18n.with_locale(:en) do
      assert_equal "Support messages", type.localized_label
      assert_equal "A new support message arrived in a conversation your team can see.", type.localized_description
      assert_equal "New support message", I18n.t(type.title_key)
      assert_equal "The proof is ready.", I18n.t(type.body_key, **type.sample_params)
      assert_equal "Sent when someone sends a support message in a conversation your team can open.",
                   I18n.t(type.trigger_key)
    end

    load_support_french!
    assert_notification_types_valid(
      types: [RecordingStudioSupport::SUPPORT_MESSAGE_RECEIVED_TYPE],
      locales: %i[en fr]
    )
  end

  def test_messages_keeps_its_own_message_received_registration
    RecordingStudioMessages.register_integration!
    RecordingStudioSupport::Engine.register_support_message_notification!
    type = RecordingStudioNotifications.notification_types.fetch(RecordingStudioMessages::MESSAGE_RECEIVED_TYPE)

    assert_equal :messages, type.category
    assert_equal [:in_app], type.default_channels
    assert_equal :user, type.audience
    refute_equal "recording_studio.support.notifications.message_received.label", type.label_key
  end

  def test_historical_message_received_locale_keys_still_resolve
    I18n.with_locale(:en) do
      assert_equal "Message received", I18n.t("recording_studio.support.notifications.message_received.label")
      assert_equal "A new message arrived in a conversation you can see.",
                   I18n.t("recording_studio.support.notifications.message_received.description")
      assert_equal "New message", I18n.t("recording_studio.support.notifications.message_received.title")
      assert_equal "The proof is ready.",
                   I18n.t("recording_studio.support.notifications.message_received.body", body: "The proof is ready.")
      assert_equal "Sent when someone sends a message in a conversation you can open.",
                   I18n.t("recording_studio.support.notifications.message_received.trigger")
    end

    load_support_french!
    I18n.with_locale(:fr) do
      assert_equal "Message reçu", I18n.t("recording_studio.support.notifications.message_received.label")
      assert I18n.exists?("recording_studio.support.notifications.message_received.description", :fr)
      assert I18n.exists?("recording_studio.support.notifications.message_received.title", :fr)
      assert I18n.exists?("recording_studio.support.notifications.message_received.body", :fr)
      assert I18n.exists?("recording_studio.support.notifications.message_received.trigger", :fr)
    end
  end

  def test_support_does_not_pass_stored_notification_text
    root = File.expand_path("..", __dir__)
    files = Dir.glob(File.join(root, "{lib,app,test,docs}/**/*.{rb,erb,yml,md}"))

    files.each do |path|
      text = File.read(path)
      refute_match(/register_notification_type\([\s\S]*?\b(?:label|description):/, text, path)
      refute_match(/RecordingStudioNotifications\.notify(?:_each|_fan_out)?\(/, text, path)
    end
  end

  def test_support_team_check_does_not_grant_on_the_group
    source = File.read(File.expand_path("../lib/recording_studio_support/messages/support_team.rb", __dir__))

    assert_includes source, "def support_team_actor?"
    assert_includes source, "role: :edit"
    refute_includes source, "sync_support_team_grants!"
    refute_includes source, "group_owner?"
    refute_includes source, "grant_access"
  end

  def test_access_button_targets_the_top_frame
    source = File.read(
      File.expand_path("../lib/recording_studio_support/messages/inbox_access_navigation.rb", __dir__)
    )

    assert_includes source, "turbo_frame: \"_top\""
    assert_includes source, "def recording_studio_accessible_button"
  end

  def test_panel_header_installs_inbox_helper_hooks
    install = File.read(File.expand_path("../lib/recording_studio_support/messages/panel_header.rb", __dir__))
    helper = File.read(File.expand_path("../app/helpers/recording_studio_support/messages_inbox_helper.rb", __dir__))
    engine = File.read(File.expand_path("../lib/recording_studio_support/engine.rb", __dir__))

    assert_includes install, "RecordingStudioMessages::PanelHelper"
    assert_includes install, "MessagesInboxHelper"
    assert_includes helper, "def messages_unread_filter_index_path"
    assert_includes helper, "def messages_panel_right_header"
    assert_includes helper, "def messages_panel_right_header_mobile"
    assert_includes helper, "def support_ticket_for_header"
    assert_includes helper, "def support_ticket_status_action"
    controls = File.read(
      File.expand_path("../app/views/recording_studio_support/support_inbox/_ticket_controls.html.erb", __dir__)
    )
    assert_includes controls, "FlatPack::Button::Dropdown::Component"
    assert_includes controls, "style: :default"
    refute_includes controls, "FlatPack::Select::Component"
    refute_includes controls, "w-56"
    refute_includes controls, "w-24"
    assert_includes helper, "Messages.support_team_actor?"
    assert_includes helper, "SUPPORT_MOUNT_KEY"
    refute_includes helper, "support_ticket_thread_bar"
    refute_includes engine, "PanelOverride"
    assert_includes engine, "PanelHeader.install!"
    runtime = File.read(File.expand_path("../lib/recording_studio_support/engine/runtime_prepares.rb", __dir__))
    reopen = File.read(
      File.expand_path("../lib/recording_studio_support/messages/reopen_on_customer_message.rb", __dir__)
    )
    refute_includes runtime, "SendMessageReopen"
    refute_includes runtime, "ReopenOnCustomerMessage"
    refute_includes runtime, "after_record"
    assert_includes reopen, "RecordingStudio.configuration.hooks.after_record"
    assert_includes reopen, "Tickets::ReopenFromCustomerMessage.call"
    assert_includes reopen, "event.recording.parent_recording"
    assert_includes reopen, "event.actor"
    assert_includes reopen, "message_recording: event.recording"
    refute_includes reopen, "to_prepare"
    refute_includes reopen, "singleton_class.prepend"
    refute File.exist?(File.expand_path("../lib/recording_studio_support/messages/send_message_reopen.rb", __dir__))
    refute File.exist?(File.expand_path("../lib/recording_studio_support/messages/panel_override.rb", __dir__))
    refute File.exist?(
      File.expand_path(
        "../app/views/overrides/recording_studio_messages/message_groups/_panel.html.erb",
        __dir__
      )
    )
  end

  def test_staff_status_menu_uses_customer_status_keys
    helper = Object.new.extend(RecordingStudioSupport::MessagesInboxHelper)
    ticket = Struct.new(:status).new("open")

    I18n.with_locale(:en) do
      assert_equal "Open", helper.support_ticket_status_label_for("open")
      assert_equal "Resolved", helper.support_ticket_status_label_for(:resolved)
      assert_equal "Waiting", helper.support_ticket_status_label_for("waiting")
      assert_equal helper.support_ticket_status_label(ticket),
                   helper.support_ticket_status_label_for(ticket.status)
    end

    I18n.backend.store_translations(:en, translated_statuses)
    assert_equal "Ouvert", helper.support_ticket_status_label_for("open")
    assert_equal "Résolu", helper.support_ticket_status_label(Struct.new(:status).new("resolved"))
    assert_equal helper.support_ticket_status_label(ticket),
                 helper.support_ticket_status_label_for("open")
  ensure
    I18n.backend.store_translations(:en, english_statuses)
  end

  private

  def load_support_french!
    path = File.expand_path("dummy/config/locales/fr.yml", __dir__)
    I18n.available_locales |= [:fr]
    I18n.backend.load_translations(path)
  end

  def translated_statuses
    { recording_studio: { support: { messages: { statuses: { open: "Ouvert", resolved: "Résolu" } } } } }
  end

  def english_statuses
    { recording_studio: { support: { messages: { statuses: { open: "Open", resolved: "Resolved" } } } } }
  end
end
