# frozen_string_literal: true

module RecordingStudioSupport
  module PublicPageSeoHelper
    SUPPORT_LAYOUT_HEAD_TAGS = [
      'meta[name="description"]',
      'meta[property="og:description"]',
      'meta[property="og:title"]',
      'meta[property="og:type"]',
      'meta[property="og:url"]',
      'meta[property="og:site_name"]'
    ].join(", ").freeze

    SUPPORT_OPEN_GRAPH_SLOTS = {
      og_title: 'meta[property="og:title"]',
      og_description: 'meta[property="og:description"]',
      og_type: 'meta[property="og:type"]',
      og_url: 'meta[property="og:url"]'
    }.freeze

    def support_public_page_seo(page)
      publishable = support_public_publishable
      document_title = support_public_page_document_title(page, publishable)
      content_for(:document_title, document_title) if document_title.present?
      recording_studio_seo_description(support_public_page_seo_description(page, publishable))
      content_for(:head, support_public_page_head_tags)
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

    def support_public_page_head_tags
      return "".html_safe unless respond_to?(:publishable_head_tags)

      html = publishable_head_tags.to_s
      return html.html_safe if html.blank?

      fragment = Nokogiri::HTML::DocumentFragment.parse(html)
      support_copy_open_graph_slots(fragment)
      fragment.css(SUPPORT_LAYOUT_HEAD_TAGS).remove
      fragment.to_html.html_safe
    end

    def support_public_publishable
      return @publishable if instance_variable_defined?(:@publishable) && @publishable.present?

      recording = @current_recording || @parent_recording
      recording.current_publishable if recording.respond_to?(:current_publishable)
    end

    private

    def support_copy_open_graph_slots(fragment)
      SUPPORT_OPEN_GRAPH_SLOTS.each do |slot, selector|
        value = fragment.at_css(selector)&.[]("content").to_s.strip.presence
        content_for(slot, value) if value.present?
      end
    end
  end
end
