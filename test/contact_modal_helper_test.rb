# frozen_string_literal: true

require "test_helper"
require_relative "../app/helpers/recording_studio_support/copy_helper"
require_relative "../app/helpers/recording_studio_support/public_section_helper"
require_relative "../app/helpers/recording_studio_support/contact_modal_helper"

class ContactModalHelperTest < Minitest::Test
  def setup
    @previous_modal = RecordingStudioSupport.configuration.contact_modal
    @helper = helper_object
  end

  def teardown
    RecordingStudioSupport.configuration.contact_modal = @previous_modal
  end

  def test_contact_modal_defaults_off
    refute RecordingStudioSupport.configuration.contact_modal
    refute @helper.support_contact_modal_enabled?
    refute @helper.support_contact_modal_available?
  end

  def test_modal_ids_match_flatpack_screen_frame
    assert_equal "support-contact", @helper.support_contact_modal_id
    assert_equal "support-contact-screen", @helper.support_contact_modal_frame_id
    assert_equal "/help/messages", @helper.support_contact_messages_path
  end

  def test_available_when_enabled_for_help_messages
    RecordingStudioSupport.configuration.contact_modal = true

    assert @helper.support_contact_modal_enabled?
    assert @helper.support_contact_modal_available?
  end

  private

  def helper_object
    Object.new.extend(helper_module)
  end

  def helper_module
    Module.new do
      include RecordingStudioSupport::PublicSectionHelper
      include RecordingStudioSupport::ContactModalHelper
    end
  end
end
