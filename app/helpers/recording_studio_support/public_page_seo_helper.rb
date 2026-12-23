# frozen_string_literal: true

module RecordingStudioSupport
  module PublicPageSeoHelper
    def support_public_page_seo(page)
      publishable = support_public_publishable
      document_title = support_public_page_document_title(page, publishable)
      content_for(:document_title, document_title) if document_title.present?
      recording_studio_seo_description(support_public_page_seo_description(page, publishable))
      content_for(:head, support_public_page_head_tags(page))
      nil
    end

    def support_public_page_seo_description(page, publishable = support_public_publishable)
      saved = publishable&.try(:seo_description).to_s.strip.presence
      return saved if saved.present?

      support_page_meta_description(page.body, description: page.description)
    end

    def support_public_page_document_title(page, publishable = support_public_publishable)
      if respond_to?(:publishable_document_title)
        title = publishable_document_title(parent_recordable: page, publishable: publishable)
        return title if title.present?
      end

      publishable&.try(:seo_title).to_s.strip.presence || page.title
    end

    def support_public_page_head_tags(page)
      return "".html_safe unless respond_to?(:publishable_head_tags)

      publishable_head_tags(
        layout_slots: true,
        parent_recordable: page,
        description: support_public_page_seo_description(page)
      ).to_s.html_safe
    end

    def support_public_publishable
      return @publishable if instance_variable_defined?(:@publishable) && @publishable.present?

      recording = @current_recording || @parent_recording
      recording.current_publishable if recording.respond_to?(:current_publishable)
    end
  end
end
