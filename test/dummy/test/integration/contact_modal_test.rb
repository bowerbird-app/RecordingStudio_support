# frozen_string_literal: true

require "test_helper"
require "devise/test/integration_helpers"

class ContactModalTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  FRAME_HEADERS = { "Turbo-Frame" => "support-contact-screen" }.freeze

  setup do
    load Rails.root.join("db/seeds.rb")
    @patron = create_support_user!(
      email: "modal-patron-#{SecureRandom.hex(4)}@example.com",
      password: "Password",
      first_name: "Casey",
      last_name: "Patron",
      time_zone: "UTC"
    )
    @previous_modal = RecordingStudioSupport.configuration.contact_modal
  end

  teardown do
    RecordingStudioSupport.configuration.contact_modal = @previous_modal
  end

  test "modal stays off by default and full pages stay unchanged" do
    RecordingStudioSupport.configuration.contact_modal = false
    sign_in @patron

    get "/help"
    assert_response :success
    refute_includes response.body, "support-contact-screen"
    refute_includes response.body, 'data-modal-id="support-contact"'
    assert_select "a[href='/help/messages']", text: "Contact support", count: 0

    get "/help/messages", headers: FRAME_HEADERS
    assert_response :success
    assert_select "h1", text: "Start a chat"
    refute_includes response.body, "support-contact-screen"
    assert_select "a[href='/help']", text: "Cancel"
  end

  test "enabled help pages mount the navigable modal and signed in triggers" do
    RecordingStudioSupport.configuration.contact_modal = true
    sign_in @patron

    get "/help"
    assert_response :success
    assert_select "#support-contact[data-controller='flat-pack--modal flat-pack--navigable']"
    assert_select "#support-contact .max-w-xl"
    refute_select "#support-contact .max-w-4xl"
    assert_select "turbo-frame#support-contact-screen"

    section = seeded_section("Getting started")
    get "/help/sections/#{section.recordable.slug}"
    assert_response :success
    assert_select "#support-contact"
    assert_select "a[href='/help/messages'][data-modal-id='support-contact']", text: "Contact support"
  end

  test "signed out contact stays a full page visit when the modal is enabled" do
    RecordingStudioSupport.configuration.contact_modal = true

    section = seeded_section("Getting started")
    get "/help/sections/#{section.recordable.slug}"

    assert_response :success
    assert_select "#support-contact"
    assert_select "a[href='/help/messages'][data-turbo-frame='_top']", text: "Contact support"
    assert_select "a[href='/help/messages'][data-modal-id='support-contact']", count: 0
  end

  test "empty inbox frame renders the start chat form and cancel closes" do
    RecordingStudioSupport.configuration.contact_modal = true
    sign_in @patron

    get "/help/messages", headers: FRAME_HEADERS

    assert_response :success
    assert_select "turbo-frame#support-contact-screen"
    assert_select "[data-fp-screen][data-title='Start a chat']"
    assert_select "form[data-fp-nav='push']"
    assert_select "button[data-fp-nav='close']", text: "Cancel"
    refute_includes response.body, "recording_studio/default_layout"
    refute_select "h1", text: "Start a chat"
  end

  test "inbox frame lists chats and start a chat pushes" do
    RecordingStudioSupport.configuration.contact_modal = true
    sign_in @patron
    ticket = open_ticket!(subject: "Need a look", body: "Need a look.")

    get "/help/messages", headers: FRAME_HEADERS

    assert_response :success
    assert_select "turbo-frame#support-contact-screen"
    assert_select "[data-fp-screen][data-title='Your Support HQ']"
    assert_select "a[href='/help/messages/#{ticket.id}'][data-turbo-frame='_top']", text: /Need a look/
    assert_select "a[href='/help/messages/#{ticket.id}'][data-fp-nav='push']", count: 0
    assert_select "a[href='/help/messages/new'][data-fp-nav='push']", text: "Start a chat"
  end

  test "new chat frame cancel goes back" do
    RecordingStudioSupport.configuration.contact_modal = true
    sign_in @patron
    open_ticket!(subject: "Already open", body: "Already open.")

    get "/help/messages/new", headers: FRAME_HEADERS

    assert_response :success
    assert_select "[data-fp-screen][data-title='Start a chat']"
    assert_select "button[data-fp-nav='back']", text: "Cancel"
    assert_select "button[data-fp-nav='close']", text: "Cancel", count: 0
  end

  test "invalid create stays on the modal form" do
    RecordingStudioSupport.configuration.contact_modal = true
    sign_in @patron

    post "/help/messages",
         params: { ticket: { subject: "", body: "" } },
         headers: FRAME_HEADERS

    assert_response :unprocessable_entity
    assert_select "turbo-frame#support-contact-screen"
    assert_select "[data-fp-screen][data-title='Start a chat']"
    assert_select "button[data-fp-nav='close']", text: "Cancel"
  end

  test "successful create breaks out of the modal to the full page thread" do
    RecordingStudioSupport.configuration.contact_modal = true
    sign_in @patron

    post "/help/messages",
         params: { ticket: { subject: "Quieter crop stuck", body: "The quieter crop is stuck." } },
         headers: FRAME_HEADERS

    assert_response :success
    ticket = RecordingStudioSupport::SupportTicket.order(:created_at).last
    assert_equal "Quieter crop stuck", ticket.subject
    assert_select "turbo-frame#support-contact-screen"
    assert_select "noscript a[href='/help/messages/#{ticket.id}'][data-turbo-frame='_top']", text: "Quieter crop stuck"
    assert_includes response.body, "Turbo.visit"
    refute_includes response.body, "Write a message"
    refute_includes response.body, "h-[min(32rem,calc(100dvh-16rem))]"

    get "/help/messages/#{ticket.id}", headers: FRAME_HEADERS
    assert_response :success
    assert_select "h1", text: "Quieter crop stuck"
    assert_includes response.body, "The quieter crop is stuck."
    assert_includes response.body, "h-[calc(100dvh-12rem)]"
    refute_includes response.body, "support-contact-screen"
    refute_select "[data-fp-screen]"
  end

  test "signed out frame request breaks out to sign in" do
    RecordingStudioSupport.configuration.contact_modal = true

    get "/help/messages", headers: FRAME_HEADERS

    assert_response :success
    assert_select "turbo-frame#support-contact-screen"
    assert_select "a[href='/users/sign_in'][data-turbo-frame='_top']", text: "Sign in"
    refute_includes response.body, "Try again"
  end

  private

  def open_ticket!(subject:, body:)
    RecordingStudioSupport::Tickets.open!(
      actor: @patron,
      subject: subject,
      body: body
    )
  end
end
