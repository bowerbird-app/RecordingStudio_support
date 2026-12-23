# frozen_string_literal: true

RecordingStudioMessages.configure do |config|
end

RecordingStudioMessages.register_message_center(
  RecordingStudioSupport::Messages::SUPPORT_MOUNT_KEY,
  parent_type: "RecordingStudioSupport::SupportCenter",
  notification_type: RecordingStudioSupport::SUPPORT_MESSAGE_RECEIVED_TYPE
)
