# frozen_string_literal: true

module RecordingStudioSupport
  class PublicPagesController < ApplicationController
    skip_before_action :authenticate_user!, raise: false
    skip_before_action :set_current_actor, raise: false
    skip_before_action :require_support_root!, raise: false

    helper RecordingStudioPublishable::ApplicationHelper if defined?(RecordingStudioPublishable::ApplicationHelper)

    def index
      @query = params[:q].to_s.strip
      assign_public_help
      return unless help_results_frame?

      render template: "recording_studio_support/public_pages/instant", layout: false
    end

    def show
      @page = @parent_recordable
      @section_recording = Pages.section_for(@parent_recording)
      @updated_at = PublicSection.article_updated_at(@page)
      @current_recording = @parent_recording
    end

    private

    def assign_public_help
      if @query.present?
        @articles = PublicSection.search_articles(@query)
        @section_recordings = []
        @page_counts = {}
      else
        @articles = []
        @section_recordings = Sections.public_index
        @page_counts = Pages.public_count_by_section(@section_recordings)
      end
    end

    def help_results_frame?
      request.headers["Turbo-Frame"].to_s == InstantPages::FRAME_ID
    end
  end
end
