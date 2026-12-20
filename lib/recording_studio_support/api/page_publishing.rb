# frozen_string_literal: true

module RecordingStudioSupport
  module Api
    module PagePublishing
      PUBLISHABLE_TYPE = "RecordingStudioPublishable::Publishable"
      ABSOLUTE_URL = %r{\Ahttps?://}i
      NULLABLE_STRING = { type: "string", nullable: true }.freeze
      TIME = { type: "string", format: "date-time", nullable: true }.freeze
      OUTPUT_KEYS = {
        status: { type: "string", enum: %w[draft published scheduled] },
        slug: NULLABLE_STRING, publish_at: TIME, unpublish_at: TIME, time_zone: NULLABLE_STRING,
        seo_title: NULLABLE_STRING, seo_description: NULLABLE_STRING, canonical_url: NULLABLE_STRING,
        meta_robots: NULLABLE_STRING, social_title: NULLABLE_STRING, social_description: NULLABLE_STRING,
        social_image_attachment_recording_id: NULLABLE_STRING, publishable_recording_id: NULLABLE_STRING,
        public_url: NULLABLE_STRING
      }.freeze
      TEXT_FIELDS = %i[
        slug time_zone seo_title seo_description canonical_url meta_robots social_title social_description
      ].freeze
      EMPTY = OUTPUT_KEYS.keys.index_with { nil }.merge(status: "draft").freeze

      module_function

      def fields(page, context)
        recording = recording_for(page, context)
        return EMPTY.dup unless recording

        preload!(recordings_for(recording, context))
        recording.instance_variable_get(:@recording_studio_support_publishing) || snapshot(recording)
      end

      def recording_for(page, context)
        target = context_value(context, :target_recording)
        return target if page_recording?(target)

        recording = context_value(context, :recording)
        return recording if page_recording?(recording) && recording.recordable == page

        Pages.recording_for(page)
      end
      private_class_method :recording_for

      def recordings_for(recording, context)
        scoped = Array(context_value(context, :scoped_recordings)).select { |entry| page_recording?(entry) }
        return scoped if scoped.any? { |entry| entry.id == recording.id }

        parent_id = recording.parent_recording_id
        return [recording] if parent_id.blank?

        RecordingStudio::Recording.kept.where(parent_recording_id: parent_id, recordable_type: PAGE_TYPE).to_a
      end
      private_class_method :recordings_for

      def preload!(recordings)
        pending = recordings.reject { |entry| entry.instance_variable_defined?(:@recording_studio_support_publishing) }
        return if pending.empty?

        children = publishable_children(pending.map(&:id))
        pending.each do |entry|
          entry.instance_variable_set(:@recording_studio_support_publishing, snapshot(entry, child: children[entry.id]))
        end
      end
      private_class_method :preload!

      def publishable_children(page_ids)
        return {} if page_ids.empty?

        RecordingStudio::Recording.kept.where(
          parent_recording_id: page_ids, recordable_type: PUBLISHABLE_TYPE
        ).preload(:recordable).index_by(&:parent_recording_id)
      end
      private_class_method :publishable_children

      def snapshot(recording, child: nil)
        child ||= publishable_children([recording.id])[recording.id]
        publishable = child&.recordable
        EMPTY.merge(column_fields(publishable)).merge(
          publishable_recording_id: child&.id&.to_s,
          public_url: public_url(recording, publishable, child)
        )
      end
      private_class_method :snapshot

      def column_fields(publishable)
        values = TEXT_FIELDS.index_with { |name| publishable&.public_send(name) }
        values.merge(
          status: status_name(publishable),
          publish_at: publishable&.publish_at&.iso8601,
          unpublish_at: publishable&.unpublish_at&.iso8601,
          social_image_attachment_recording_id: publishable&.social_image_attachment_recording_id&.to_s
        )
      end
      private_class_method :column_fields

      def status_name(publishable)
        snapshot = RecordingStudioPublishable::Api::PublishableSnapshot
        return snapshot.api_status(publishable) if publishable && snapshot.respond_to?(:api_status)
        return "draft" unless publishable
        return "scheduled" if publishable.scheduled_for_future?
        return "published" if publishable.published_state?

        "draft"
      end
      private_class_method :status_name

      def public_url(recording, publishable, child)
        return unless publishable&.currently_published? && child

        url = RecordingStudioPublishable::Routing.url_for(
          publishable_recording: child, publishable: publishable, parent_recordable_type: recording.recordable_type
        )
        url.to_s if url.to_s.match?(ABSOLUTE_URL)
      end
      private_class_method :public_url

      def page_recording?(recording)
        recording.respond_to?(:recordable_type) && recording.recordable_type == PAGE_TYPE
      end
      private_class_method :page_recording?

      def context_value(context, name)
        context.public_send(name) if context.respond_to?(name)
      end
      private_class_method :context_value
    end
  end
end
