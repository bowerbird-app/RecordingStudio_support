# frozen_string_literal: true

ENV["RAILS_ENV"] ||= "test"

require_relative "../config/environment"
require "rails/test_help"
require_relative "recording_studio_write_policy"

module SupportRecordHelpers
  def record_support_center(parent_recording)
    center = RecordingStudioSupport::SupportCenters.for_parent(parent_recording) ||
      parent_recording.record(RecordingStudioSupport::SupportCenter)
    grant_center_access!(center, Current.actor)
    center
  end

  def grant_center_access!(center, actor)
    return if actor.blank? || center.blank?

    parent = center.parent_recording || center.root_recording
    grant_role!(parent, actor, :admin) if parent && parent != center
    grant_role!(center, actor, :admin)
  end

  def admin_support_tree(actor = Current.actor)
    admin = RecordingStudio.create_root_recording!(AdminRoot.find_or_create_by!(name: "Admin"), actor: actor)
    grant_role!(admin, actor, :admin) if actor
    center = record_support_center(admin)
    [admin, center]
  end

  def record_support_section(root_recording, title: "Getting started")
    center = support_center_for(root_recording)
    (center.root_recording || center).record(
      RecordingStudioSupport::SupportSection,
      parent_recording: center
    ) do |section|
      section.title = title
    end
  end

  def support_center_for(recording)
    return recording if recording.recordable_type == "RecordingStudioSupport::SupportCenter"
    if recording.recordable_type == RecordingStudioSupport.parent_root_type
      return record_support_center(recording)
    end

    admin = RecordingStudio.create_root_recording!(AdminRoot.find_or_create_by!(name: "Admin"), actor: Current.actor)
    record_support_center(admin)
  end

  def record_support_page(root_recording, section_recording, title:, body: "Body")
    root = section_recording.root_recording || root_recording
    root.record(
      RecordingStudioSupport::SupportPage,
      parent_recording: section_recording
    ) do |page|
      page.title = title
      page.body = body
    end
  end

  def seeded_section(title)
    RecordingStudio::Recording.kept.where(
      recordable_type: "RecordingStudioSupport::SupportSection"
    ).find { |recording| recording.recordable.title == title }
  end

  def record_help_view!(recording: nil, recording_id: nil, at: Time.current, actor: nil)
    attributes = RecordingStudioSupport::HelpPageViews.attributes_for(
      recording: recording,
      occurred_at: at,
      actor: actor
    )
    attributes[:recording_id] = recording_id if recording_id
    RecordingStudioViews::ViewLog.insert_all!([attributes])
    RecordingStudioViews::ViewLog.find(attributes[:id])
  end

  def ingest_help_view_from_page
    script = css_select("script[data-recording-studio-views-context]").first
    context = script ? JSON.parse(script.text) : {}
    event_id = SecureRandom.uuid
    token = css_select('meta[name="csrf-token"]').first
    post "/recording_studio_views/views",
         params: { event_id: event_id, token: context["token"], path: request.path.presence || "/" },
         as: :json,
         headers: {
           "CONTENT_TYPE" => "application/json",
           "HTTP_ORIGIN" => "http://www.example.com",
           "HTTP_X_CSRF_TOKEN" => token ? token["content"] : "",
           "HTTP_USER_AGENT" => "Mozilla/5.0 Chrome/120.0"
         }
    session = integration_session
    session.instance_variable_set(:@app, Rails.application)
    session.instance_variable_set(:@controller, nil)
    session.instance_variable_set(:@url_options, nil)
    RecordingStudioViews::ViewLog.find_by(id: event_id)
  end

  def revise_support_ticket!(ticket, actor: Current.actor, **changes)
    writer = actor || User.find_by(email: "admin@admin.com")
    RecordingStudioSupport::Tickets.update!(ticket, actor: writer, **changes)
    RecordingStudioSupport::Tickets.find!(ticket.id)
  end

  def create_support_user!(email:, password: "Password", first_name:, last_name:, time_zone: "UTC")
    user = User.new(
      email: email,
      password: password,
      password_confirmation: password
    )
    user.skip_confirmation!
    user.save!
    RecordingStudioUser.record_profile!(
      user,
      actor: user,
      first_name: first_name,
      last_name: last_name,
      time_zone: time_zone
    )
    user
  end

  def direct_access_roles(recording, actor)
    RecordingStudioAccessible.access_recordings_for_actor(recording: recording, actor: actor).map do |access|
      access.recordable.role.to_s
    end
  end

  def with_strict_write_policy
    previous = RecordingStudio.configuration.authorize_write
    RecordingStudio.configuration.authorize_write = lambda { |**context|
      RecordingStudioSupportDummy::RecordingStudioWritePolicy.allowed?(**context)
    }
    yield
  ensure
    RecordingStudio.configuration.authorize_write = previous
  end

  def grant_admin!(recording, actor)
    grant_role!(recording, actor, :admin)
  end

  def grant_role!(recording, actor, role)
    return if recording.blank? || actor.blank?

    held = RecordingStudioAccessible.role_for(actor: actor, recording: recording).to_s
    wanted = role.to_s
    return if held == wanted
    return if held == "admin"

    if wanted == "admin"
      result = RecordingStudioAccessible.bootstrap_owner_access!(recording: recording, actor: actor)
      return if result.success?
      raise result.error if result.failure? && !manager_grant?(result)
    end

    owner = owner_for_grant(recording, actor)
    result = RecordingStudioAccessible.grant_access(
      recording: recording,
      actor: actor,
      role: role,
      manager_actor: owner
    )
    return if result.success? || already_granted?(result)

    raise result.error
  end

  def already_granted?(result)
    manager_grant?(result)
  end

  # Accessible 0.44 bootstraps an owned root only. A support center is not a
  # root, so the first admin on that center is grant_access from the root admin.
  def manager_grant?(result)
    return false unless result.failure?

    result.error.to_s.match?(/already exists|already granted|Bootstrap is only allowed|use grant_access/i)
  end

  def owner_for_grant(recording, actor)
    existing = existing_admin_actor(recording)
    return existing if existing

    root = recording.respond_to?(:root_recording) ? recording.root_recording : nil
    if root && root != recording
      existing = existing_admin_actor(root)
      return existing if existing
    end

    admin = User.find_by(email: "admin@admin.com")
    bootstrap_actor = [admin, actor].compact.find do |candidate|
      RecordingStudioAccessible.role_for(actor: candidate, recording: recording).to_s == "admin"
    end
    return bootstrap_actor if bootstrap_actor

    bootstrap_actor = admin || actor
    target = root || recording
    result = RecordingStudioAccessible.bootstrap_owner_access!(recording: target, actor: bootstrap_actor)
    unless result.success? || manager_grant?(result)
      raise result.error
    end
    existing_admin_actor(recording) || existing_admin_actor(target) || bootstrap_actor
  end

  def existing_admin_actor(recording)
    RecordingStudioAccessible.access_recordings_for(recording).each do |access_recording|
      recordable = access_recording.recordable
      next unless recordable&.role.to_s == "admin"

      found = recordable.actor
      return found if found
    end
    nil
  end

  def seeded_page(title)
    RecordingStudio::Recording.kept.where(
      recordable_type: "RecordingStudioSupport::SupportPage"
    ).find { |recording| recording.recordable.title == title }
  end
end

module TicketNoticeHelpers
  def deliver_ticket_notices
    yield if block_given?
    perform_enqueued_jobs(only: RecordingStudioMessages::NotifyGrantedActorsJob)
  end

  def message_received_for(actor)
    RecordingStudioNotifications::Notification.where(
      recipient: actor,
      notification_type: %w[message_received message_received_personal support_message_received]
    )
  end

  def clear_ticket_notice_jobs
    clear_enqueued_jobs
    clear_performed_jobs
  end
end

module ActiveSupport
  class TestCase
    include ActiveJob::TestHelper
    include SupportRecordHelpers
    include TicketNoticeHelpers
  end
end

# Users 0.32 adds Devise confirmable. Dummy seeds and tests sign people in
# without a confirmation email.
module DummySkipConfirmation
  def save(...)
    confirm_for_dummy_sign_in!
    super
  end

  def save!(...)
    confirm_for_dummy_sign_in!
    super
  end

  private

  def confirm_for_dummy_sign_in!
    skip_confirmation! if respond_to?(:skip_confirmation!) && !confirmed?
  end
end
User.prepend(DummySkipConfirmation)

module ActionDispatch
  class IntegrationTest
    include SupportRecordHelpers

    def assert_flatpack_rounded_theme
      assert_select "html[data-theme='rounded']"
    end
  end
end
