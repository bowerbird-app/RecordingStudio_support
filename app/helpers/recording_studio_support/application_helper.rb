# frozen_string_literal: true

module RecordingStudioSupport
  module ApplicationHelper
    include RecordingStudioSupport::CopyHelper
    include RecordingStudioSupport::PublicSectionHelper
    include RecordingStudioSupport::ListHelper
    include RecordingStudioSupport::BodyHelper
    include RecordingStudioSupport::PublicPageSeoHelper
    include RecordingStudioSupport::ContactModalHelper

    def support_page_meta_description(body, description: nil)
      summary = description.to_s.strip.presence
      return summary if summary.present?

      Body.meta_description(body)
    end

    def recording_studio_publishable
      if respond_to?(:main_app) && main_app.respond_to?(:recording_studio_publishable)
        return main_app.recording_studio_publishable
      end

      RecordingStudioPublishable::Engine.routes.url_helpers
    end

    def support_page_chrome(title:, subtitle: nil, **nav)
      content_for(:title, title)
      content_for(:subtitle, subtitle) if subtitle.present?

      kwargs = { round: true, style: :default }
      %i[back_href back_tooltip anchor_href anchor_tooltip anchor_icon].each do |key|
        kwargs[key] = nav[key] if nav[key].present?
      end
      flat_pack_page_nav(**kwargs)
      nil
    end

    def support_page_updated_on(time)
      return if time.blank?

      Copy.t("article.updated", date: Copy.l(time.to_date, format: :long))
    end

    def support_help_title
      RecordingStudioSupport.configuration.help_title
    end

    def support_help_subtitle
      RecordingStudioSupport.configuration.help_subtitle
    end

    def support_public_help_title
      Copy.defaulted(
        RecordingStudioSupport.configuration.public_help_title,
        Configuration::DEFAULTS[:public_help_title],
        "help.title"
      )
    end

    def support_public_help_subtitle
      Copy.defaulted(
        RecordingStudioSupport.configuration.public_help_subtitle,
        Configuration::DEFAULTS[:public_help_subtitle],
        "help.subtitle"
      )
    end

    def support_public_help_path
      return main_app.public_help_path if respond_to?(:main_app) && main_app.respond_to?(:public_help_path)

      RecordingStudioSupport.configuration.public_pages_path
    end

    def support_public_section_path(recording, **options)
      slug = support_public_section_slug(recording)

      if respond_to?(:main_app) && main_app.respond_to?(:public_help_section_path)
        return main_app.public_help_section_path(slug, **options)
      end

      path = "#{support_public_help_path}/sections/#{slug}"
      return path if options.blank?

      "#{path}?#{options.to_query}"
    end

    def support_public_section_slug(recording)
      recording&.recordable&.slug.presence || recording&.id
    end

    def support_recording_title(recording)
      return unless recording.respond_to?(:recordable)

      recording.recordable&.title
    end

    def support_search_routes
      if respond_to?(:main_app) && main_app.respond_to?(:recording_studio_search)
        return main_app.recording_studio_search
      end

      recording_studio_search if respond_to?(:recording_studio_search)
    end

    def support_public_section_instant_search_path(recording)
      slug = support_public_section_slug(recording)

      if respond_to?(:main_app) && main_app.respond_to?(:public_help_section_instant_search_path)
        return main_app.public_help_section_instant_search_path(slug)
      end

      "#{support_public_help_path}/sections/#{slug}/instant_search"
    end

    def support_page_search_items(page_recordings)
      Array(page_recordings).filter_map do |recording|
        page = recording.recordable
        next if page.blank?

        {
          title: page.title,
          href: page_path(recording),
          meta: support_page_status_badge(recording)
        }
      end
    end
  end
end
