# frozen_string_literal: true

module RecordingStudioSupport
  module Sitemaps
    SOURCE_NAME = :support_help
    HELP_TYPE = "Help"
    SECTION_TYPE = "Help section"

    module_function

    def register!
      return unless defined?(RecordingStudioSitemaps)

      RecordingStudioSitemaps.register_source(SOURCE_NAME) do |batch|
        entries.each { |entry| batch << entry }
      end
    end

    def entries
      sections = Sections.public_index.to_a
      counts = Pages.public_count_by_section(sections)
      section_entries = sections.filter_map { |recording| section_entry(recording, counts) }
      help = help_entry(section_entries)
      help ? [help, *section_entries] : section_entries
    end

    def help_entry(section_entries)
      sitemap_entry(
        path: help_path,
        lastmod: section_entries.filter_map(&:lastmod).max,
        title: help_title,
        type: HELP_TYPE
      )
    end

    def section_entry(recording, counts)
      return if counts[recording.id].to_i < 1

      section = recording.recordable
      return if section.blank?

      sitemap_entry(
        path: section_path(recording),
        lastmod: section_lastmod(recording),
        title: section.title,
        type: SECTION_TYPE,
        recording: recording
      )
    end

    def sitemap_entry(path:, lastmod:, title:, type:, recording: nil)
      loc = RecordingStudioSitemaps::AbsoluteUrl.call(path)
      return if loc.blank?

      RecordingStudioSitemaps::Entry.new(
        loc: loc,
        lastmod: lastmod,
        title: title,
        type: type,
        recording: recording
      )
    end

    def section_lastmod(recording)
      Pages.public_for_section(recording).filter_map { |page| PublicSection.article_updated_at(page) }.max
    end

    def help_path
      helpers = url_helpers
      return helpers.public_help_path if helpers.respond_to?(:public_help_path)

      RecordingStudioSupport.configuration.public_pages_path
    end

    def section_path(recording)
      slug = recording.recordable&.slug.presence || recording.id
      helpers = url_helpers
      return helpers.public_help_section_path(slug) if helpers.respond_to?(:public_help_section_path)

      "#{help_path.to_s.chomp('/')}/sections/#{slug}"
    end

    def help_title
      Copy.defaulted(
        RecordingStudioSupport.configuration.public_help_title,
        Configuration::DEFAULTS[:public_help_title],
        "help.title"
      )
    end

    def url_helpers
      Rails.application.routes.url_helpers
    end
  end
end
