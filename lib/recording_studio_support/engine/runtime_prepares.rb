# frozen_string_literal: true

module RecordingStudioSupport
  class Engine < ::Rails::Engine
    initializer "recording_studio_support.search_instant" do
      config.to_prepare do
        search = defined?(RecordingStudioSearch::InstantSearchesController) &&
                 RecordingStudioSearch::InstantSearchesController
        search&.prepend(SearchInstantLivePages) unless search&.ancestors&.include?(SearchInstantLivePages)
      end
    end

    initializer "recording_studio_support.metrics" do
      config.to_prepare { RecordingStudioSupport::Metrics.register! }
    end

    initializer "recording_studio_support.messages" do
      config.to_prepare do
        RecordingStudioSupport::Engine.register_support_message_notification!
        if defined?(RecordingStudioMessages::MembershipLock)
          RecordingStudioMessages::MembershipLock.install_authorizer_wrap!
        end
      end
    end

    initializer "recording_studio_support.publishable_helpers" do
      config.to_prepare do
        next unless defined?(RecordingStudioPublishable::PublishedController)

        RecordingStudioPublishable::PublishedController.helper RecordingStudioSupport::ApplicationHelper
      end
    end

    initializer "recording_studio_support.sitemaps" do
      config.to_prepare { RecordingStudioSupport::Sitemaps.register! }
    end

    def self.register_support_message_notification!
      return unless defined?(RecordingStudioMessages) && defined?(RecordingStudioNotifications)

      key = "recording_studio.support.notifications.support_message_received"
      RecordingStudioNotifications.register_notification_type(
        RecordingStudioSupport::SUPPORT_MESSAGE_RECEIVED_TYPE,
        label_key: "#{key}.label", description_key: "#{key}.description",
        title_key: "#{key}.title", body_key: "#{key}.body", trigger_key: "#{key}.trigger",
        params: RecordingStudioMessages::NOTICE_PARAMS, sample_params: RecordingStudioMessages::NOTICE_SAMPLE,
        icon: :chat_bubble_left, category: :messages, audience: :admin, scope: :root,
        default_channels: %i[in_app email], available_channels: %i[in_app email push]
      )
    end
  end
end
