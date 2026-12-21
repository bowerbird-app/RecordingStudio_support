# frozen_string_literal: true

require "test_helper"
require "devise/test/integration_helpers"

class CustomerI18nTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    load Rails.root.join("db/seeds.rb")
    @user = User.find_by!(email: "admin@admin.com")
  end

  test "language selector sits in the dummy top nav" do
    get "/help"

    assert_response :success
    assert_select "form[action='/recording_studio_internationalization/locale']"
    assert_includes response.body, "English"
    assert_includes response.body, "Français"
    assert_select "html[lang='en']"
    assert_select ".dummy-language-selector"
    assert_select ".fp-top-nav__right .dummy-language-selector"
  end

  test "help home article and messages stay English until the host locale changes" do
    get "/help"

    assert_response :success
    assert_includes response.body, "Hi, how can we help?"
    assert_select "input[name='q'][placeholder='Search support']"
    assert_includes response.body, "1 article"
    assert_select "html[lang='en']"

    page = seeded_page("How do I sign in?").recordable
    get page.published_url

    assert_response :success
    assert_match(/\bUpdated [A-Z][a-z]+ \d{1,2}, \d{4}\b/, response.body)
    assert_select "a[aria-label='Home'][href='/help']"
    assert_select "a[href='/help/messages']", text: "Contact support"

    sign_in @user
    get "/help/messages"

    assert_response :success
    assert_select "title", text: "Start a chat"
    assert_select "h1", text: "Start a chat"
    assert_select "[aria-label='Home'][href='/help']"
    assert_select "a[href='/help']", text: "Cancel"
    refute_includes response.body, "Your Support HQ"
    refute_includes response.body, "Your notes to support, all in one place."
    refute_includes response.body, "No support chats yet"
    refute_includes response.body, "New ticket"
    assert_select "a[href='/help/messages/new']", text: "Start a chat", count: 0

    sign_in User.find_by!(email: "jordan.lee@example.com")
    get "/help/messages"

    assert_response :success
    assert_select "title", text: "Your Support HQ"
    assert_select "h1", text: "Your Support HQ"
    assert_includes response.body, "Start a chat"
    refute_includes response.body, "New ticket"
  end

  test "dummy French locale renders help home an article and messages" do
    switch_to_french

    get "/help"

    assert_response :success
    assert_select "html[lang='fr']"
    assert_includes response.body, "Salut, comment peut-on aider ?"
    assert_select "input[name='q'][placeholder='Rechercher dans l’aide']"
    assert_includes response.body, "1 article"
    refute_includes response.body, "Hi, how can we help?"
    refute_includes response.body, "Search support"

    page = seeded_page("How do I sign in?").recordable
    get page.published_url

    assert_response :success
    assert_includes response.body, "Mis à jour le"
    assert_select "a[aria-label='Accueil'][href='/help']"
    assert_select "a[href='/help/messages']", text: "Contacter l’assistance"
    refute_includes response.body, "Updated "
    refute_includes response.body, "Contact support"

    sign_in User.find_by!(email: "jordan.lee@example.com")
    get "/help/messages"

    assert_response :success
    assert_select "title", text: "Votre QG d’assistance"
    assert_select "h1", text: "Votre QG d’assistance"
    refute_includes response.body, "Vos notes à l’assistance, au même endroit."
    assert_includes response.body, "Démarrer un chat"
    assert_includes response.body, "Where did my invoice go?"
    assert_includes response.body, "New card did not stick"
    refute_includes response.body, "Your Support HQ"
    refute_includes response.body, "Your notes to support, all in one place."
    refute_includes response.body, "Start a chat"
    refute_includes response.body, "New ticket"
    refute_includes response.body, "No support chats yet"
    refute_includes response.body, "No tickets yet"
    refute_includes response.body, "Write a message"

    sign_out @user
    guest = create_support_user!(
      email: "french-guest-#{SecureRandom.hex(4)}@example.com",
      password: "Password",
      first_name: "Camille",
      last_name: "Guest",
      time_zone: "UTC"
    )
    sign_in guest
    get "/help/messages"

    assert_response :success
    visible = css_select("main").text
    assert_select "title", text: "Démarrer un chat"
    assert_select "h1", text: "Démarrer un chat"
    assert_select "[aria-label='Accueil'][href='/help']"
    assert_select "a[href='/help']", text: "Annuler"
    assert_includes visible, "Démarrer un chat"
    refute_includes visible, "Pas encore de chat d’assistance"
    refute_match(/\bNo support chats yet\b/, visible)
    refute_match(/\bNo tickets yet\b/, visible)
    refute_match(/\bWrite a message\b/, visible)
    refute_match(/\bStart a chat\b/, visible)
    refute_includes visible, "Priorité"
    assert_select "select[name='ticket[priority]']", count: 0
    assert_select "a[href='/help/messages/new']", text: "Démarrer un chat", count: 0
  end

  test "config and helper text overrides still win" do
    previous_title = RecordingStudioSupport.configuration.public_help_title
    previous_label = RecordingStudioSupport.configuration.public_contact_label
    RecordingStudioSupport.configuration.public_help_title = "Acme help"
    RecordingStudioSupport.configuration.public_contact_label = "Email us"

    get "/help"

    assert_response :success
    assert_includes response.body, "Acme help"
    refute_includes response.body, "Hi, how can we help?"

    get "/help/sections/getting-started"

    assert_response :success
    assert_select "a[href='/help/messages']", text: "Email us"
  ensure
    RecordingStudioSupport.configuration.public_help_title = previous_title
    RecordingStudioSupport.configuration.public_contact_label = previous_label
  end

  private

  def switch_to_french
    patch "/recording_studio_internationalization/locale", params: { locale: "fr", return_to: "/help" }
    follow_redirect!
  end
end
