# frozen_string_literal: true

module RecordingStudioSupport
  module ContactModalHelper
    CONTACT_MODAL_ID = "support-contact"

    def support_contact_modal_enabled?
      RecordingStudioSupport.configuration.contact_modal == true
    end

    def support_contact_modal_id
      CONTACT_MODAL_ID
    end

    def support_contact_modal_frame_id
      "#{support_contact_modal_id}-screen"
    end

    def support_contact_modal_request?
      return false unless support_contact_modal_enabled?
      return false unless respond_to?(:request) && request

      request.headers["Turbo-Frame"].to_s == support_contact_modal_frame_id
    end

    def support_contact_messages_path
      "#{RecordingStudioSupport.configuration.public_pages_path.to_s.chomp('/')}/messages"
    end

    def support_contact_modal_available?
      support_contact_modal_enabled? &&
        support_public_contact_href.to_s == support_contact_messages_path
    end

    def support_contact_signed_in?
      return true if respond_to?(:current_user) && current_user.present?
      return true if respond_to?(:current_support_actor) && current_support_actor.present?

      false
    end

    def support_contact_modal_trigger?
      support_contact_modal_available? && support_contact_signed_in?
    end

    def support_public_contact_link_data(turbo_frame: nil)
      data = {}
      data[:turbo_frame] = turbo_frame if turbo_frame.present?
      return data unless support_contact_modal_trigger?

      data.merge(
        modal_id: support_contact_modal_id,
        modal_title: support_public_contact_label,
        controller: "recording-studio-support--contact-modal",
        action: "click->recording-studio-support--contact-modal#open"
      )
    end

    def support_contact_modal
      return unless support_contact_modal_available?
      return if @support_contact_modal_rendered

      @support_contact_modal_rendered = true
      render "recording_studio_support/shared/contact_modal"
    end

    def support_append_contact_modal
      return unless support_contact_modal_available?

      content_for :body_end, support_contact_modal
      nil
    end

    def support_contact_modal_thread_height_class
      "h-[min(32rem,calc(100dvh-16rem))]"
    end

    def support_contact_sign_in_path
      return new_user_session_path if respond_to?(:new_user_session_path)
      return main_app.new_user_session_path if respond_to?(:main_app) && main_app.respond_to?(:new_user_session_path)

      "/users/sign_in"
    end
  end
end
