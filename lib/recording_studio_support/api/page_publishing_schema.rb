# frozen_string_literal: true

module RecordingStudioSupport
  module Api
    module PagePublishingSchema
      EXAMPLES = {
        status: "published", slug: "how-do-i-get-a-receipt", publish_at: "2026-12-08T12:00:00Z", unpublish_at: nil,
        time_zone: "UTC", seo_title: "Get a receipt", seo_description: "Open Billing to download a receipt.",
        canonical_url: "https://example.test/help/receipt", meta_robots: "index,follow",
        social_title: "Get a receipt", social_description: "Open Billing to download a receipt.",
        social_image_attachment_recording_id: nil, publishable_recording_id: "a1b2c3d4-e5f6-7890-abcd-ef1234567890",
        public_url: "https://example.test/help/receipt"
      }.freeze
      DESCRIPTIONS = {
        status: "Publish state: draft, published, or scheduled.",
        slug: "Public URL slug. Blank when unset.",
        publish_at: "When the page goes live. Blank when unset.",
        unpublish_at: "When the live page returns to draft. Blank when unset.",
        time_zone: "Time zone for publish_at and unpublish_at. Blank when unset.",
        seo_title: "Title used in search results. Blank when unset.",
        seo_description: "Line under the title in search results. Blank when unset.",
        canonical_url: "Preferred public URL. Blank when unset.",
        meta_robots: "Search-engine robots value. Blank when unset.",
        social_title: "Title used when the page is shared. Blank when unset.",
        social_description: "Description used when the page is shared. Blank when unset.",
        social_image_attachment_recording_id: "Image attachment recording id for social shares. Blank when unset.",
        publishable_recording_id: "Publishable child recording id. Blank without saved publishing settings.",
        public_url: "Absolute public page URL when the page is live and a host is configured. Blank otherwise."
      }.freeze

      module_function

      def fields
        PagePublishing::OUTPUT_KEYS.to_h do |name, schema|
          [name, schema.merge(description: DESCRIPTIONS.fetch(name), example: EXAMPLES[name])]
        end
      end
    end
  end
end
