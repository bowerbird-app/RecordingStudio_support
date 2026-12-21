# frozen_string_literal: true

module RecordingStudioSupport
  module ContactModalResponses
    extend ActiveSupport::Concern

    included do
      prepend_before_action :break_out_unsigned_contact_modal!
    end

    private

    def render_new_ticket(status: :ok)
      if support_contact_modal_request?
        render :new, status: status, layout: false
      else
        render :new, status: status
      end
    end

    def render_created_ticket_in_modal
      @group_recording = RecordingStudioSupport::Tickets.group_recording_for(@ticket)
      return head :not_found if @group_recording.blank?

      load_ticket_thread!
      render :show, layout: false
    end

    def break_out_unsigned_contact_modal!
      return unless support_contact_modal_request?
      return if support_contact_signed_in?

      render :sign_in_breakout, layout: false
    end
  end
end
