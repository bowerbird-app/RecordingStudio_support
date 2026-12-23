# frozen_string_literal: true

require "test_helper"
require "devise/test/integration_helpers"

class PublicSupportPagesTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    load Rails.root.join("db/seeds.rb")
    @user = User.find_by!(email: "admin@admin.com")
  end

  test "help index emits seo tags with a clean canonical url" do
    get "/help"

    assert_response :success
    assert_select "title", text: "Hi, how can we help?"
    assert_select "meta[name='description']", count: 1
    assert_select "meta[name='description'][content=?]", "Find an answer."
    assert_select "link[rel='canonical']", count: 1
    assert_select "link[rel='canonical'][href=?]", "#{request.base_url}/help"
    assert_select "meta[property='og:url']", count: 1
    assert_select "meta[property='og:url'][content=?]", "#{request.base_url}/help"
    assert_select "meta[name='robots'][content=?]", "index,follow"
  end

  test "help search keeps the canonical url clean and asks robots not to index" do
    get "/help", params: { q: "sign in" }

    assert_response :success
    assert_select "link[rel='canonical'][href=?]", "#{request.base_url}/help"
    assert_select "meta[property='og:url'][content=?]", "#{request.base_url}/help"
    refute_includes css_select("link[rel='canonical']").first["href"], "q="
    refute_includes css_select("meta[property='og:url']").first["content"], "q="
    assert_select "meta[name='robots'][content=?]", "noindex,follow"
  end

  test "section show emits seo tags with a clean canonical url" do
    get "/help/sections/getting-started"

    assert_response :success
    assert_select "title", text: "Getting started"
    assert_select "meta[name='description']", count: 1
    assert_select "meta[name='description'][content=?]", "Find answers in Getting started."
    assert_select "link[rel='canonical'][href=?]", "#{request.base_url}/help/sections/getting-started"
    assert_select "meta[property='og:url'][content=?]", "#{request.base_url}/help/sections/getting-started"
    assert_select "meta[name='robots'][content=?]", "index,follow"
  end

  test "section search keeps the canonical url clean and asks robots not to index" do
    get "/help/sections/getting-started", params: { q: "sign in" }

    assert_response :success
    assert_select "link[rel='canonical'][href=?]", "#{request.base_url}/help/sections/getting-started"
    assert_select "meta[property='og:url'][content=?]", "#{request.base_url}/help/sections/getting-started"
    refute_includes css_select("link[rel='canonical']").first["href"], "q="
    refute_includes css_select("meta[property='og:url']").first["content"], "q="
    assert_select "meta[name='robots'][content=?]", "noindex,follow"
  end

  test "logged out visitors see help sections" do
    get "/help"

    assert_response :success
    assert_flatpack_rounded_theme
    assert_includes response.body, "Hi, how can we help?"
    refute_match(/>\s*Help\s*</, response.body)
    refute_includes css_select("main").text, "Find an answer."
    assert_includes response.body, "Getting started"
    assert_includes response.body, "Billing"
    assert_includes response.body, "Developers"
    refute_includes response.body, "How do I change my password?"
    assert_select "body[data-recording-studio-default-layout='true']", count: 1
    assert_includes response.body, "flat-pack-page-nav"
    assert_select "[aria-label='Go back']"
    assert_select "a[aria-label='Close']", count: 0
    refute_includes response.body, "flat-pack-top-nav"
    refute_includes response.body, "recording_studio_publishable/application"
    refute_includes response.body, "Sign out"
    refute_includes response.body, 'href="/users/sign_in"'
    refute_includes response.body, "Open help pages"
    refute_includes response.body, "recordable"
    assert_includes response.body, "flat_pack/application"
    assert_select "form[role='search'][class~='w-full']"
    assert_select "input[name='q'][placeholder='Search support']"
    assert_includes response.body, "max-w-none"
    assert_includes response.body, "search-padding-y-lg"
    assert_includes response.body, "fp-search"
    refute_includes response.body, "--search-input-background-color: var(--color-white)"
    refute_includes response.body, "--search-input-border-color: var(--surface-border-color)"
    refute_includes response.body, "--search-padding-y-lg: 1.125rem"
    refute_includes response.body, "--search-padding-inline-lg: 3.25rem"
    assert_includes response.body, "fp-card-hover-strong"
    refute_includes response.body, "shadow-md"
    assert_includes response.body, "grid-cols-1"
    assert_includes response.body, "lg:grid-cols-3"
    assert_includes response.body, "text-center"
    assert_includes response.body, "font-size: var(--page-title-h1-size)"
    refute_includes response.body, "--page-title-h1-size: var(--text-5xl)"
    assert_includes response.body, "gap-8"
    assert_includes response.body, "card-padding-lg"
    assert_select "ul[role='list']", count: 0
    refute_includes response.body, "chevron-right"
    refute_includes response.body, "badge-default-background-color"
    refute_includes response.body, "[&amp;_input]:py-3.5"
    assert_includes response.body, "1 article"
    assert_includes response.body, "2 articles"
    assert_select "svg path", minimum: 3
    refute_includes response.body, "data-flat-pack--icon-name-value"
    refute_includes response.body, "flat-pack--icon"
    refute_includes response.body, "1 page"
    refute_includes response.body, "2 pages"
    refute_includes response.body, "<span>Read</span>"
    refute_includes response.body, "<span>Open</span>"
  end

  test "logged out visitors can read a published page" do
    page = seeded_page("How do I sign in?").recordable
    path = page.published_url

    assert path.present?

    get path

    assert_response :success
    assert_flatpack_rounded_theme
    assert_includes response.body, "How do I sign in?"
    assert_select "title", text: "How do I sign in?"
    assert_select "meta[name='description']" do |nodes|
      assert_match(/Use the email and password you were given/, nodes.first["content"])
      refute_includes nodes.first["content"], "<"
      refute_includes nodes.first["content"], "<p>"
    end
    assert_select "meta[property='og:title'][content=?]", "How do I sign in?"
    assert_includes response.body, "Use the email and password you were given"
    assert_includes response.body, "Open the sign-in page"
    assert_includes response.body, "Your email"
    assert_includes response.body, "Getting started"
    assert_select "[class*='badge-default-background-color']", text: "Getting started"
    assert_select "div.items-start.gap-1\\.5 [class*='badge-default-background-color']", text: "Getting started"
    refute_select "div.items-center.gap-1\\.5"
    refute_select "div.text-center.gap-1\\.5"
    assert_select "h2", text: "Open the sign-in page"
    assert_select "h2", text: "Enter your details"
    assert_select "ul li", text: "Your email"
    assert_select "img[src='/how-to-sign-in.jpg'][alt='Sign-in form']"
    assert_select "figure img[src='/how-to-sign-in.jpg']"
    assert_includes response.body, "width: 100%; height: auto"
    assert_includes response.body, "font-size: var(--page-title-h1-size)"
    refute_includes response.body, "--page-title-h1-size: var(--text-5xl)"
    assert_includes response.body, "text-center"
    assert_select "h1 + p", text: /\bUpdated [A-Z][a-z]+ \d{1,2}, \d{4}\b/
    refute_includes response.body, "flat-pack-timestamp"
    refute_select "time.flat-pack-timestamp"
    refute_includes response.body, "How do I change my password?"
    refute_includes response.body, "This page is live"
    refute_includes response.body, "Not live yet"
    refute_includes response.body, "Pictures"
    refute_includes response.body, "Move to trash"
    refute_includes response.body, ">Edit<"
    refute_includes response.body, "/admin/access"
    refute_includes response.body, "Related"
    assert_select "body[data-recording-studio-default-layout='true']", count: 1
    assert_includes response.body, "data-recording-studio-views-context"
    assert_includes response.body, "flat-pack-page-nav"
    assert_select "[aria-label='Go back']"
    assert_select "a[aria-label='Go back'][href='/help/sections/getting-started']"
    assert_select "a[aria-label='Home'][href='/help']"
    assert_select "a[aria-label='Close']", count: 0
    refute_includes response.body, "flat-pack-top-nav"
    refute_includes response.body, "recording_studio_publishable/application"
    refute_includes response.body, "Sign out"
    refute_includes response.body, 'href="/users/sign_in"'
    refute_includes response.body, "Open help pages"
    refute_includes response.body, "recordable"

    view = ingest_help_view_from_page
    assert view
    assert_equal seeded_page("How do I sign in?").id, view.recording_id
    assert_nil view.actor_id
  end

  test "published article meta description prefers description over body" do
    current = seeded_page("How do I update payment details?")
    path = current.recordable.published_url
    assert path.present?

    get path

    assert_response :success
    assert_select "meta[name='description']" do |nodes|
      assert_equal "Open billing and save the card you want us to use.", nodes.first["content"]
    end
  end

  test "published article meta description falls back to body when description blank" do
    current = seeded_page("How do I update payment details?")
    path = current.recordable.published_url
    assert path.present?

    current.root_recording.revise(current, actor: User.find_by!(email: "admin@admin.com")) do |page|
      page.description = nil
      page.body = "<p>Pay &amp; save the card. &lt;Keep receipts&gt;.</p>"
    end
    update_publishable!(current, seo_description: "")

    get path

    assert_response :success
    assert_select "title", text: "How do I update payment details?"
    assert_select "meta[name='description']" do |nodes|
      content = nodes.first["content"]
      assert_equal "Pay & save the card. <Keep receipts>.", content
    end
  end

  test "published article head uses saved publishable seo without duplicate layout tags" do
    current = seeded_page("How do I sign in?")
    path = current.recordable.published_url
    assert path.present?

    update_publishable!(
      current,
      seo_title: "Sign in to Studio",
      seo_description: "Use the invite email and password.",
      canonical_url: "https://example.test/help/sign-in",
      meta_robots: "noindex,follow",
      social_title: "Studio sign in",
      social_description: "Open the sign-in page and use your invite."
    )

    get path

    assert_response :success
    assert_select "h1", text: "How do I sign in?"
    assert_select "title", text: "Sign in to Studio"
    assert_select "meta[name='description']", count: 1
    assert_select "meta[name='description'][content=?]", "Use the invite email and password."
    assert_select "link[rel='canonical']", count: 1
    assert_select "link[rel='canonical'][href=?]", "https://example.test/help/sign-in"
    assert_select "meta[name='robots']", count: 1
    assert_select "meta[name='robots'][content=?]", "noindex,follow"
    assert_select "meta[property='og:title']", count: 1
    assert_select "meta[property='og:title'][content=?]", "Studio sign in"
    assert_select "meta[property='og:description']", count: 1
    assert_select "meta[property='og:description'][content=?]", "Open the sign-in page and use your invite."
    assert_select "meta[property='og:type']", count: 1
    assert_select "meta[property='og:type'][content=?]", "article"
    assert_select "meta[property='og:url']", count: 1
    assert_select "meta[property='og:url'][content=?]", "#{request.base_url}#{path}"
    assert_select "meta[property='og:site_name']", count: 1
    assert_select "meta[name='twitter:title'][content=?]", "Studio sign in"
    assert_select "meta[name='twitter:description'][content=?]", "Open the sign-in page and use your invite."
  end

  test "published article canonical falls back to the public help url" do
    current = seeded_page("How do I sign in?")
    path = current.recordable.published_url
    assert path.present?

    update_publishable!(current, canonical_url: "")

    get path

    assert_response :success
    assert_select "link[rel='canonical']", count: 1
    assert_select "link[rel='canonical']" do |nodes|
      assert_equal "#{request.base_url}#{path}", nodes.first["href"]
    end
  end

  test "published article meta description separates adjacent body blocks" do
    current = seeded_page("How do I update payment details?")
    path = current.recordable.published_url
    assert path.present?

    current.root_recording.revise(current, actor: User.find_by!(email: "admin@admin.com")) do |page|
      page.description = nil
      page.body = "<p>Ask a teammate personally.</p><h2>What this means for you</h2>"
    end
    update_publishable!(current, seo_description: "")

    get path

    assert_response :success
    assert_select "meta[name='description'][content=?]", "Ask a teammate personally. What this means for you"
  end

  test "published billing article shows header without related pages" do
    current = seeded_page("How do I update payment details?")
    related = seeded_page("Where is my invoice?")
    path = current.recordable.published_url
    related_path = related.recordable.published_url

    assert path.present?
    assert related_path.present?

    get path

    assert_response :success
    assert_select "h1", text: "How do I update payment details?"
    assert_select "[class*='badge-default-background-color']", text: "Billing"
    assert_select "div.items-start.gap-1\\.5 [class*='badge-default-background-color']", text: "Billing"
    refute_select "div.items-center.gap-1\\.5"
    refute_select "div.text-center.gap-1\\.5"
    assert_includes response.body, 'class="w-fit"'
    assert_select "meta[name='description'][content=?]", "Open billing and save the card you want us to use."
    assert_select "h1 + p", text: /\bUpdated [A-Z][a-z]+ \d{1,2}, \d{4}\b/
    refute_select "h1 + p", text: /Open billing and save the card you want us to use/
    assert_includes response.body, "fp-content"
    refute_includes response.body, "flat-pack-content-editor-content"
    assert_includes response.body, "mt-8"
    assert_includes response.body, "mb-8"
    assert_includes response.body, "pb-8"
    assert_select "h2", text: "Open billing"
    assert_select "h2", text: "Add or replace a card"
    assert_select "h2", text: "Save and confirm"
    assert_select "img[src='/how-to-update-payment.jpg'][alt*='Billing']"
    assert_select "figure img[src='/how-to-update-payment.jpg']"
    assert_select "ol.flat-pack-list", count: 1
    # Flatpack 0.1.197+: dense lists use flex gap instead of space-y.
    assert_select "ol.flat-pack-list.gap-1", count: 1
    assert_select "ol.flat-pack-list li", text: /Name on the card/
    assert_select "ol.flat-pack-list li", text: /Card number/
    assert_select "ol.flat-pack-list li", text: /Expiry and security code/
    assert_select "ol.flat-pack-list li[class*='py-3']", count: 0
    assert_select "ol.flat-pack-list li[class*='px-4']", count: 0
    assert_includes response.body, "You can keep more than one card on file in some plans"
    assert_includes response.body, "Need a receipt instead?"
    refute_match(/opacity-75[^>]*>You can keep more than one card/, response.body)
    refute_select "[class*='surface-muted-content-color']", text: /You can keep more than one card/
    refute_select "[class*='surface-muted-content-color']", text: /Need a receipt/
    assert_match(/\bUpdated [A-Z][a-z]+ \d{1,2}, \d{4}\b/, response.body)
    refute_match(/\bago\b/, css_select("main").text)
    assert_select "a[aria-label='Home'][href='/help']"
    refute_includes response.body, "Related"
    assert_select "a[href=?]", related_path, count: 0
  end

  test "logged out visitors cannot read a draft page" do
    recording = seeded_page("How do I change my password?")
    page = recording.recordable
    publishable_recording = recording.publishable_child_recording

    assert publishable_recording
    refute page.indexable?

    get "/help/#{publishable_recording.id}/how-do-i-change-my-password"

    assert_response :not_found
  end

  test "signed in owner can preview a draft on the authenticated show" do
    sign_in @user
    recording = seeded_page("How do I change my password?")

    get "/admin/support/#{recording.id}"

    assert_response :success
    assert_select "body[data-recording-studio-default-layout='true']", count: 1
    assert_flatpack_rounded_theme
    assert_includes response.body, "How do I change my password?"
    assert_includes response.body, ">Draft<"
    refute_includes response.body, "This page is live."
    refute_includes response.body, "Not live yet"
    assert_includes response.body, "publishable_quick_actions_#{recording.id}"
    assert_includes response.body, "Publish now"
    refute_includes response.body, "Sign out"
    refute_includes response.body, "Studio Workspace"
    assert_includes response.body, "/recordings/#{recording.id}/publishable/preview"
    assert_includes response.body, "/recordings/#{recording.id}/publishable/search"
    refute_includes response.body, "/recordings/#{recording.id}/publishable/edit"
    refute_includes response.body, "recordable"
  end

  test "logged out visitors search published articles from help" do
    page = seeded_page("How do I sign in?").recordable

    get "/help", params: { q: "sign in" }

    assert_response :success
    assert_select "form[role='search']"
    assert_select "input[name='q'][value='sign in']"
    assert_select "turbo-frame#support_page_search_results"
    assert_select "a[href=?]", page.published_url, text: /How do I sign in?/
    assert_includes response.body, "Getting started"
    assert_includes response.body, "Use the address your workspace gave you"
    assert_includes response.body, "Need something else?"
    refute_includes response.body, "How do I update payment details?"
    refute_includes response.body, "How do I change my password?"
    refute_includes response.body, "2 articles"
    refute_includes response.body, "lg:grid-cols-3"
    refute_includes response.body, "Sign out"
    refute_includes response.body, "--search-input-background-color: var(--color-white)"
    refute_includes response.body, "--search-padding-y-lg: 1.125rem"
  end

  test "help search matches a published article body" do
    page = seeded_page("How do I update payment details?").recordable

    get "/help", params: { q: "security code" }

    assert_response :success
    assert_select "a[href=?]", page.published_url, text: /How do I update payment details?/
    assert_includes response.body, "Billing"
    refute_includes response.body, "How do I sign in?"
    refute_includes response.body, "How do I change my password?"
  end

  test "blank help query still lists sections" do
    get "/help", params: { q: "   " }

    assert_response :success
    assert_includes response.body, "Getting started"
    assert_includes response.body, "Billing"
    assert_includes response.body, "Developers"
    assert_includes response.body, "lg:grid-cols-3"
    refute_includes response.body, "How do I sign in?"
  end

  test "help search with no hits shows the empty state" do
    get "/help", params: { q: "no-such-help-article" }

    assert_response :success
    assert_includes response.body, "Nothing matches that"
    assert_includes response.body, "Try another keyword or"
    refute_includes response.body, "Getting started"
    refute_includes response.body, "Billing"
    assert_select "a.flat-pack-link.underline[href='/help/messages'][data-turbo-frame='_top']",
                  text: "contact support", count: 1
    assert_select "a.fp-button", text: "Contact support", count: 0
  end

  test "help search hides drafts and trashed articles" do
    get "/help", params: { q: "account settings" }

    assert_response :success
    assert_includes response.body, "Nothing matches that"
    refute_includes response.body, "How do I change my password?"

    invoice = seeded_page("Where is my invoice?")
    invoice.recording_studio_trashable_trash!(actor: @user)

    get "/help", params: { q: "Last four digits" }

    assert_response :success
    assert_includes response.body, "Nothing matches that"
    refute_select "h3", text: "Where is my invoice?"
  end

  test "help search hides articles when their section is trashed" do
    seeded_section("Developers").recording_studio_trashable_trash!(actor: @user)

    get "/help", params: { q: "API key" }

    assert_response :success
    refute_includes response.body, "Where do I find my API key?"
    assert_includes response.body, "Nothing matches that"
  end

  test "help results frame returns articles without the page chrome" do
    get "/help", params: { q: "sign in" }, headers: { "Turbo-Frame" => "support_page_search_results" }

    assert_response :success
    assert_select "turbo-frame#support_page_search_results", count: 1
    assert_includes response.body, "How do I sign in?"
    refute_includes response.body, "Hi, how can we help?"
    refute_includes response.body, "flat-pack-page-nav"
  end

  test "logged out visitors see published pages on a section and drafts stay hidden" do
    section = seeded_section("Getting started")
    slug = section.recordable.slug
    page = seeded_page("How do I sign in?").recordable
    path = page.published_url

    assert_equal "getting-started", slug
    assert path.present?

    get "/help/sections/#{slug}"

    assert_response :success
    assert_includes response.body, "Getting started"
    assert_includes response.body, "Find answers in Getting started."
    assert_includes response.body, "How do I sign in?"
    refute_includes response.body, "How do I change my password?"
    refute_includes response.body, "Published"
    assert_select "input[name='q'][placeholder=?]", "Search in Getting started…"
    assert_includes response.body, "search-padding-y-lg"
    refute_includes response.body, "--search-input-background-color: var(--color-white)"
    refute_includes response.body, "--search-padding-y-lg: 1.125rem"
    assert_select "a[href=?]", path, text: /How do I sign in?/
    assert_select "body[data-recording-studio-default-layout='true']", count: 1
    assert_flatpack_rounded_theme
    assert_includes response.body, "flat-pack-page-nav"
    assert_select "[aria-label='Go back']", count: 0
    assert_select "a[href='/help'][aria-label='Home']"
    assert_select "a[aria-label='Close']", count: 0
    refute_includes response.body, "flat-pack-breadcrumb"
    assert_includes response.body, "flat-pack-timestamp"
    assert_includes response.body, "fp-card-hover-strong"
    assert_includes response.body, "gap-6"
    assert_includes response.body, "mt-10"
    assert_includes response.body, "card-padding-lg"
    assert_includes response.body, 'data-background="default"'
    refute_includes response.body, "shadow-md dark:shadow-lg"
    assert_select "h3", text: "How do I sign in?"
    assert_includes response.body, "grid-cols-1"
    refute_includes response.body, "Sign out"
    refute_includes response.body, 'href="/users/sign_in"'
    refute_includes response.body, "recordable"
    assert_includes response.body, "Need something else in Getting started?"
    assert_select "a[href='/help/messages'][data-turbo-frame='_top']", text: "Contact support"
    assert_select "ul[role='list']", count: 0
    refute_includes response.body, "chevron-right"
    refute_includes response.body, "<span>Read</span>"
    refute_includes response.body, "<span>Open</span>"
  end

  test "section hides contact when public_contact_href is blank" do
    section = seeded_section("Getting started")
    previous_href = RecordingStudioSupport.configuration.public_contact_href
    RecordingStudioSupport.configuration.public_contact_href = nil

    get "/help/sections/#{section.recordable.slug}"

    assert_response :success
    refute_includes response.body, "Need something else"
    refute_includes response.body, "Contact support"
  ensure
    RecordingStudioSupport.configuration.public_contact_href = previous_href
  end

  test "billing section shows configured subtitle snippet cards and contact when set" do
    section = seeded_section("Billing")
    payment = seeded_page("How do I update payment details?").recordable
    invoice = seeded_page("Where is my invoice?").recordable

    previous_href = RecordingStudioSupport.configuration.public_contact_href
    previous_label = RecordingStudioSupport.configuration.public_contact_label
    RecordingStudioSupport.configuration.public_contact_href = "mailto:help@example.com"
    RecordingStudioSupport.configuration.public_contact_label = "Contact support"

    get "/help/sections/#{section.recordable.slug}"

    assert_response :success
    assert_includes response.body, "Billing"
    assert_includes response.body, "Payments, invoices, and plan changes."
    assert_select "input[name='q'][placeholder=?]", "Search in Billing…"
    assert_select "a[href=?]", payment.published_url
    assert_select "a[href=?]", invoice.published_url
    assert_includes response.body, "From your workspace, open Billing"
    assert_includes response.body, "Open Billing, then Invoices"
    assert_includes response.body, "Need something else in Billing?"
    assert_select "a[href=?][data-turbo-frame='_top']", "mailto:help@example.com", text: "Contact support"
    assert_select "a[href='/help'][aria-label='Home']"
    refute_includes response.body, "flat-pack-breadcrumb"
    assert_includes response.body, "fp-card-hover-strong"
    assert_includes response.body, "gap-6"
    assert_includes response.body, "card-padding-lg"
    assert_includes response.body, 'data-background="default"'
    refute_includes response.body, "shadow-md dark:shadow-lg"
    refute_includes response.body, "Published"
  ensure
    RecordingStudioSupport.configuration.public_contact_href = previous_href
    RecordingStudioSupport.configuration.public_contact_label = previous_label
  end

  test "public section search with no hits shows empty state" do
    section = seeded_section("Getting started")

    get "/help/sections/#{section.recordable.slug}", params: { q: "no-such-help-page" }

    assert_response :success
    assert_includes response.body, "Nothing matches that"
    assert_includes response.body, "Try another keyword or"
    refute_includes response.body, "Try another word."
    refute_includes response.body, "How do I sign in?"
    assert_select "a.flat-pack-link.underline[href='/help/messages'][data-turbo-frame='_top']", text: "contact support", count: 1
    assert_select "a.fp-button", text: "Contact support", count: 0
    refute_includes response.body, "Need something else in Getting started?"
  end

  test "published article shows contact card when public_contact_href is set" do
    page = seeded_page("How do I sign in?").recordable
    path = page.published_url

    assert path.present?

    get path

    assert_response :success
    assert_includes response.body, "Need something else in Getting started?"
    assert_select "a[href='/help/messages'][data-turbo-frame='_top']", text: "Contact support"
  end

  test "published article hides contact when public_contact_href is blank" do
    page = seeded_page("How do I sign in?").recordable
    path = page.published_url
    previous_href = RecordingStudioSupport.configuration.public_contact_href
    RecordingStudioSupport.configuration.public_contact_href = nil

    get path

    assert_response :success
    refute_includes response.body, "Need something else"
    refute_includes response.body, "Contact support"
  ensure
    RecordingStudioSupport.configuration.public_contact_href = previous_href
  end

  test "section search empty state hides contact when public_contact_href is blank" do
    section = seeded_section("Getting started")
    previous_href = RecordingStudioSupport.configuration.public_contact_href
    RecordingStudioSupport.configuration.public_contact_href = nil

    get "/help/sections/#{section.recordable.slug}", params: { q: "no-such-help-page" }

    assert_response :success
    assert_includes response.body, "Nothing matches that"
    assert_includes response.body, "Try another keyword."
    refute_includes response.body, "contact support"
    refute_includes response.body, "Contact support"
  ensure
    RecordingStudioSupport.configuration.public_contact_href = previous_href
  end

  test "public section search finds pages by title via trigram" do
    section = seeded_section("Getting started")

    get "/help/sections/#{section.recordable.slug}", params: { q: "sign in" }

    assert_response :success
    assert_includes response.body, "How do I sign in?"
  end

  test "public section uuid bookmarks redirect to the slug url" do
    section = seeded_section("Getting started")

    get "/help/sections/#{section.id}"

    assert_response :moved_permanently
    assert_redirected_to "/help/sections/getting-started"
  end

  test "signed in visitors do not see Sign out or workspace chrome on help" do
    sign_in @user

    get "/help"

    assert_response :success
    refute_includes response.body, "Sign out"
    refute_includes response.body, "Studio Workspace"

    path = seeded_page("How do I sign in?").recordable.published_url
    get path

    assert_response :success
    refute_includes response.body, "Sign out"
    refute_includes response.body, "Studio Workspace"
  end

  test "logged out visitors cannot preview support team pages" do
    recording = seeded_page("How do I change my password?")

    get "/admin/support/#{recording.id}"

    assert_response :redirect
    assert_match "/users/sign_in", response.redirect_url
  end

  test "logged out visitors are sent from old support bookmarks to admin" do
    get "/support"

    assert_redirected_to "/admin"

    get "/support/sections/#{seeded_section('Billing').id}"

    assert_redirected_to "/admin"
  end

  def update_publishable!(page_recording, **attributes)
    result = RecordingStudioPublishable::Services::Publishables::Update.call(
      parent_recording: page_recording,
      actor: User.find_by!(email: "admin@admin.com"),
      attributes: attributes
    )
    raise result.error if result.failure?
  end

  test "logged out visitors are asked to sign in for support screens" do
    get "/admin/support/new"

    assert_response :redirect
    assert_match "/users/sign_in", response.redirect_url
  end
end
