# frozen_string_literal: true

module RecordingStudioSupport
  class UserMessagesController < ApplicationController
    skip_before_action :require_support_root!, raise: false

    helper RecordingStudioMessages::PanelHelper if defined?(RecordingStudioMessages::PanelHelper)
    helper RecordingStudioMessages::InboxHelper if defined?(RecordingStudioMessages::InboxHelper)
    helper RecordingStudioAccessible::AvatarsHelper if defined?(RecordingStudioAccessible::AvatarsHelper)
    helper RecordingStudioSupport::MessagesInboxHelper
    include RecordingStudioSupport::MessagesInboxHelper
    include RecordingStudioSupport::ContactModalHelper
    include RecordingStudioSupport::ContactModalResponses

    before_action :require_signed_in_actor!
    before_action :set_ticket, only: :show

    def index
      @tickets = RecordingStudioSupport::Tickets.for_actor(current_support_actor)
      if @tickets.any?
        render :index, layout: false if support_contact_modal_request?
        return
      end

      prepare_new_ticket
      @first_support_chat_form = true
      render_new_ticket
    end

    def new
      prepare_new_ticket
      render_new_ticket if support_contact_modal_request?
    end

    def create
      @ticket = open_ticket!
      if support_contact_modal_request?
        render_created_ticket_in_modal
      else
        redirect_to help_message_path_for(@ticket), notice: Copy.t("messages.sent")
      end
    rescue ArgumentError, ActiveRecord::RecordInvalid, RecordingStudioMessages::Error,
           RecordingStudioSupport::Tickets::AlreadyExists => e
      render_new_ticket_error(e)
    end

    def show
      @group_recording = RecordingStudioSupport::Tickets.group_recording_for(@ticket)
      return head :not_found if @group_recording.blank?
      return deny_support_access! unless ticket_visible_to_actor?

      load_ticket_thread!
      render :show, layout: false if support_contact_modal_request?
    end

    private

    def open_ticket!
      RecordingStudioSupport::Tickets.open!(
        actor: current_support_actor,
        subject: ticket_params[:subject],
        body: ticket_params[:body]
      )
    end

    def prepare_new_ticket
      @ticket = SupportTicket.new(priority: :normal)
      @body = ""
    end

    def render_new_ticket_error(error)
      @ticket = SupportTicket.new(
        subject: ticket_params[:subject],
        priority: :normal
      )
      @ticket.errors.add(:base, error.message)
      @body = ticket_params[:body]
      @first_support_chat_form = RecordingStudioSupport::Tickets.for_actor(current_support_actor).none?
      render_new_ticket(status: :unprocessable_entity)
    end

    def load_ticket_thread!
      @mount_recording = @group_recording.parent_recording
      @group_recordings = [@group_recording]
      @message_recordings = RecordingStudioMessages.message_recordings(@group_recording)
    end

    def set_ticket
      @ticket = RecordingStudioSupport::Tickets.find!(params[:id])
    rescue ActiveRecord::RecordNotFound
      head :not_found
    end

    def ticket_visible_to_actor?
      return false unless defined?(RecordingStudioAccessible)

      RecordingStudioAccessible.authorized?(
        actor: current_support_actor,
        recording: @group_recording,
        role: :view
      )
    end

    def ticket_params
      params.fetch(:ticket, {}).permit(:subject, :body)
    end

    def require_signed_in_actor!
      return if current_support_actor.present?

      authenticate_user! if respond_to?(:authenticate_user!)
      return if current_support_actor.present?

      head :unauthorized
    end
  end
end
