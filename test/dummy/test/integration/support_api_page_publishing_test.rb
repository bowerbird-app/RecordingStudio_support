# frozen_string_literal: true

require "test_helper"

class SupportApiPagePublishingTest < ActionDispatch::IntegrationTest
  PUBLIC_ROOT = "/recording_studio_api/api/v1"
  OPERATIONS_ROOT = "/recording_studio_api/apis/operations/v1"
  PUBLISHING_KEYS = %w[
    status slug publish_at unpublish_at time_zone seo_title seo_description canonical_url
    meta_robots social_title social_description social_image_attachment_recording_id
    publishable_recording_id public_url
  ].freeze
  PUBLIC_PAGE_KEYS = %w[
    id type parent_id root_id created_at updated_at title description icon body
  ].freeze

  setup do
    @support_user = User.create!(
      email: "api-publish-#{SecureRandom.hex(4)}@example.com",
      password: "Password",
      password_confirmation: "Password"
    )
    Current.actor = @support_user
    @workspace = Workspace.create!(name: "API publish #{SecureRandom.hex(4)}")
    @root = RecordingStudio.create_root_recording!(@workspace, actor: @support_user)
    @admin_root = RecordingStudio.create_root_recording!(
      AdminRoot.find_or_create_by!(name: "Admin"),
      actor: @support_user
    )
    grant_role!(@admin_root, @support_user, :admin)
    bootstrap_owner!(@root, @support_user)
    @section = record_support_section(@root, title: "Publishing #{SecureRandom.hex(4)}")
    @live = record_support_page(
      @root, @section, title: "Live publishing #{SecureRandom.hex(4)}", body: "Live body"
    )
    @draft = record_support_page(
      @root, @section, title: "Draft publishing #{SecureRandom.hex(4)}", body: "Draft body"
    )
    @bare = record_support_page(
      @root, @section, title: "Bare publishing #{SecureRandom.hex(4)}", body: "Bare body"
    )
    publish!(@live, slug: "live-publish-#{SecureRandom.hex(4)}", status: "published")
    publish!(@draft, slug: "draft-publish-#{SecureRandom.hex(4)}", status: "draft")
    update_publishable!(
      @live,
      seo_title: "Sign in to Studio",
      seo_description: "Use the email and password from your invite.",
      canonical_url: "https://example.test/help/sign-in",
      meta_robots: "noindex,follow",
      social_title: "Studio sign in",
      social_description: "Open the sign-in page and use your invite."
    )

    @workspace_token = provision_token(
      access_point: @root,
      actor: @support_user,
      role: :view,
      name: "Workspace publish #{SecureRandom.hex(4)}"
    )
    @editor_operations_token = provision_token(
      access_point: @admin_root,
      actor: @support_user,
      role: :edit,
      name: "Support operations publish #{SecureRandom.hex(4)}"
    )
    Current.actor = nil
  end

  teardown do
    Current.actor = nil
  end

  test "operations show returns the current publishing and seo snapshot" do
    get "#{OPERATIONS_ROOT}/support_pages/#{@live.id}",
        headers: auth(@editor_operations_token),
        as: :json

    assert_response :success
    body = response.parsed_body
    assert_publishing_keys(body)
    assert_equal "published", body.fetch("status")
    assert_equal "Sign in to Studio", body.fetch("seo_title")
    assert_equal "Use the email and password from your invite.", body.fetch("seo_description")
    assert_equal "https://example.test/help/sign-in", body.fetch("canonical_url")
    assert_equal "noindex,follow", body.fetch("meta_robots")
    assert_equal "Studio sign in", body.fetch("social_title")
    assert_equal "Open the sign-in page and use your invite.", body.fetch("social_description")
    assert_equal @live.reload.publishable_child_recording.id, body.fetch("publishable_recording_id")
    refute body.key?("just_published")
  end

  test "operations list and nested section pages include publishing fields" do
    get "#{OPERATIONS_ROOT}/support_pages", headers: auth(@editor_operations_token), as: :json

    assert_response :success
    listed = response.parsed_body.fetch("records").find { |record| record.fetch("id") == @live.id }
    assert listed
    assert_publishing_keys(listed)
    assert_equal "Sign in to Studio", listed.fetch("seo_title")

    get "#{OPERATIONS_ROOT}/support_sections/#{@section.id}/pages",
        headers: auth(@editor_operations_token),
        as: :json

    assert_response :success
    nested = response.parsed_body.fetch("records").find { |record| record.fetch("id") == @live.id }
    assert nested
    assert_publishing_keys(nested)
    assert_equal listed.fetch("status"), nested.fetch("status")
    assert_equal listed.fetch("seo_title"), nested.fetch("seo_title")
    assert_equal listed.fetch("slug"), nested.fetch("slug")
  end

  test "a page with no saved publishing settings returns draft blanks" do
    assert_nil @bare.reload.current_publishable

    get "#{OPERATIONS_ROOT}/support_pages/#{@bare.id}",
        headers: auth(@editor_operations_token),
        as: :json

    assert_response :success
    body = response.parsed_body
    assert_publishing_keys(body)
    assert_equal "draft", body.fetch("status")
    PUBLISHING_KEYS.without("status").each do |key|
      assert_nil body[key]
    end
  end

  test "operations show matches the publish response for the same page" do
    post "#{OPERATIONS_ROOT}/support_pages/#{@draft.id}/actions/publish",
         headers: auth(@editor_operations_token),
         as: :json

    assert_response :success
    published = response.parsed_body

    get "#{OPERATIONS_ROOT}/support_pages/#{@draft.id}",
        headers: auth(@editor_operations_token),
        as: :json

    assert_response :success
    shown = response.parsed_body
    PUBLISHING_KEYS.each do |key|
      next unless published.key?(key)

      assert_equal published.fetch(key), shown.fetch(key), key
    end
    refute shown.key?("just_published")
  end

  test "public page list and show stay without publishing fields" do
    get "#{PUBLIC_ROOT}/support_pages/#{@live.id}", headers: auth(@workspace_token), as: :json

    assert_response :success
    public_show = response.parsed_body
    PUBLIC_PAGE_KEYS.each { |key| assert public_show.key?(key), key }
    PUBLISHING_KEYS.each { |key| refute public_show.key?(key), key }

    get "#{PUBLIC_ROOT}/support_pages", headers: auth(@workspace_token), as: :json

    assert_response :success
    public_list = response.parsed_body.fetch("records").find { |record| record.fetch("id") == @live.id }
    assert public_list
    PUBLISHING_KEYS.each { |key| refute public_list.key?(key), key }
  end

  test "operations page list loads publishing settings without a query per page" do
    extra = 3.times.map do |index|
      page = record_as_support_team do
        record_support_page(
          @root, @section, title: "Counted #{index} #{SecureRandom.hex(4)}", body: "Body"
        )
      end
      publish!(page, slug: "counted-#{index}-#{SecureRandom.hex(4)}", status: "published")
      page
    end

    queries = count_publishable_queries do
      get "#{OPERATIONS_ROOT}/support_pages",
          headers: auth(@editor_operations_token),
          params: { limit: 50 },
          as: :json
    end

    assert_response :success
    ids = response.parsed_body.fetch("records").map { |record| record.fetch("id") }
    extra.each { |page| assert_includes ids, page.id }
    assert_operator queries, :<=, 4
  end

  private

  def assert_publishing_keys(body)
    PUBLISHING_KEYS.each { |key| assert body.key?(key), key }
  end

  def count_publishable_queries
    count = 0
    callback = lambda do |_name, _started, _finished, _id, payload|
      sql = payload[:sql].to_s
      count += 1 if sql.include?("recording_studio_publishable_publishables") ||
                    (sql.include?("recording_studio_recordings") && sql.include?(PagePublishingType))
    end
    ActiveSupport::Notifications.subscribed(callback, "sql.active_record") { yield }
    count
  end

  def publish!(page_recording, slug:, status:)
    result = RecordingStudioPublishable::Services::Publishables::Update.call(
      parent_recording: page_recording,
      actor: @support_user,
      attributes: { slug: slug, status: status }
    )
    raise result.error if result.failure?
  end

  def update_publishable!(page_recording, **attributes)
    result = RecordingStudioPublishable::Services::Publishables::Update.call(
      parent_recording: page_recording,
      actor: @support_user,
      attributes: attributes
    )
    raise result.error if result.failure?
  end

  def record_as_support_team
    previous = Current.actor
    Current.actor = @support_user
    yield
  ensure
    Current.actor = previous
  end

  def bootstrap_owner!(recording, actor)
    result = RecordingStudioAccessible.bootstrap_owner_access!(recording: recording, actor: actor)
    return if result.success?

    raise result.error
  end

  def provision_token(access_point:, actor:, role:, name:)
    result = RecordingStudioApi::Services::ProvisionApiClient.call(
      access_point_recording: access_point,
      manager_actor: actor,
      role: role,
      name: name
    )
    raise result.error unless result.success?

    payload = result.value
    token_result = RecordingStudioApi::Services::IssueOauthAccessToken.call(
      grant_type: "client_credentials",
      client_id: payload.fetch(:credential).oauth_client_id,
      client_secret: payload.fetch(:token),
      api: payload.fetch(:api_client).api_key
    )
    raise token_result.error unless token_result.success?

    token_result.value.fetch(:access_token)
  end

  def auth(token)
    { "Authorization" => "Bearer #{token}" }
  end

  PagePublishingType = RecordingStudioSupport::Api::PagePublishing::PUBLISHABLE_TYPE
end
