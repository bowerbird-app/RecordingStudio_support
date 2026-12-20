# frozen_string_literal: true

require "test_helper"

class RecordingStudioSupportTest < Minitest::Test
  def test_version_matches_release
    assert_equal "0.43.4", ::RecordingStudioSupport::VERSION
  end

  def test_lockfiles_pin_this_gem_version
    version = ::RecordingStudioSupport::VERSION
    expected = "recording_studio_support (#{version})"

    assert_includes File.read(File.expand_path("../Gemfile.lock", __dir__)), expected
    assert_includes File.read(File.expand_path("dummy/Gemfile.lock", __dir__)), expected
  end

  def test_engine_exists
    assert_kind_of Class, ::RecordingStudioSupport::Engine
  end

  def test_gemspec_pins_recording_studio_kit_and_support_mixins
    gemspec = File.read(File.expand_path("../recording_studio_support.gemspec", __dir__))

    assert_includes gemspec, 'spec.add_dependency "recording_studio", ">= 7.0.0", "< 8.0"'
    assert_includes gemspec, 'spec.add_dependency "flat_pack", ">= 0.2.0", "< 1.0"'
    assert_includes gemspec, 'spec.add_dependency "view_component", ">= 4.14", "< 5"'
    assert_includes gemspec, 'spec.add_dependency "recording_studio_accessible", ">= 0.44.0", "< 2.0"'
    assert_includes gemspec, 'spec.add_dependency "recording_studio_admin", ">= 2.16.0", "< 3.0"'
    assert_includes gemspec, 'spec.add_dependency "recording_studio_attachable", ">= 0.28.0", "< 2.0"'
    assert_includes gemspec, 'spec.add_dependency "recording_studio_messages", ">= 0.49.0", "< 2.0"'
    assert_includes gemspec, 'spec.add_dependency "recording_studio_metrics", ">= 0.9.0", "< 2.0"'
    assert_includes gemspec, 'spec.add_dependency "recording_studio_notifications", ">= 0.25.0", "< 2.0"'
    assert_includes gemspec, 'spec.add_dependency "recording_studio_notifications_email", ">= 0.5.4", "< 2.0"'

    spec = Gem::Specification.load(File.expand_path("../recording_studio_support.gemspec", __dir__))
    requirements = spec.dependencies.to_h { |dependency| [dependency.name, dependency.requirement] }

    refute requirements.fetch("flat_pack").satisfied_by?(Gem::Version.new("0.1.376"))
    assert requirements.fetch("flat_pack").satisfied_by?(Gem::Version.new("0.2.0"))
    refute requirements.fetch("flat_pack").satisfied_by?(Gem::Version.new("1.0.0"))
    refute requirements.fetch("recording_studio_notifications").satisfied_by?(Gem::Version.new("0.24.0"))
    assert requirements.fetch("recording_studio_notifications").satisfied_by?(Gem::Version.new("0.25.0"))
    assert requirements.fetch("recording_studio_notifications").satisfied_by?(Gem::Version.new("1.0.0"))
    refute requirements.fetch("recording_studio_notifications").satisfied_by?(Gem::Version.new("2.0.0"))
    refute requirements.fetch("recording_studio_notifications_email").satisfied_by?(Gem::Version.new("0.5.3"))
    assert requirements.fetch("recording_studio_notifications_email").satisfied_by?(Gem::Version.new("0.5.4"))
    assert requirements.fetch("recording_studio_notifications_email").satisfied_by?(Gem::Version.new("1.0.0"))
    refute requirements.fetch("recording_studio_notifications_email").satisfied_by?(Gem::Version.new("2.0.0"))
    refute requirements.fetch("recording_studio_accessible").satisfied_by?(Gem::Version.new("0.43.0"))
    assert requirements.fetch("recording_studio_accessible").satisfied_by?(Gem::Version.new("0.44.0"))
    assert requirements.fetch("recording_studio_accessible").satisfied_by?(Gem::Version.new("1.0.0"))
    refute requirements.fetch("recording_studio_accessible").satisfied_by?(Gem::Version.new("2.0.0"))
    refute requirements.fetch("recording_studio_messages").satisfied_by?(Gem::Version.new("0.48.0"))
    assert requirements.fetch("recording_studio_messages").satisfied_by?(Gem::Version.new("0.49.0"))
    assert requirements.fetch("recording_studio_messages").satisfied_by?(Gem::Version.new("1.0.0"))
    refute requirements.fetch("recording_studio_messages").satisfied_by?(Gem::Version.new("2.0.0"))
    refute requirements.fetch("recording_studio").satisfied_by?(Gem::Version.new("6.14.0"))
    assert requirements.fetch("recording_studio").satisfied_by?(Gem::Version.new("7.0.0"))
    refute requirements.fetch("recording_studio").satisfied_by?(Gem::Version.new("8.0.0"))
    refute requirements.fetch("recording_studio_admin").satisfied_by?(Gem::Version.new("2.15.0"))
    assert requirements.fetch("recording_studio_admin").satisfied_by?(Gem::Version.new("2.16.0"))
    refute requirements.fetch("recording_studio_admin").satisfied_by?(Gem::Version.new("3.0.0"))
    refute requirements.fetch("recording_studio_moveable").satisfied_by?(Gem::Version.new("4.1.1"))
    assert requirements.fetch("recording_studio_moveable").satisfied_by?(Gem::Version.new("5.0.0"))
    assert requirements.fetch("recording_studio_moveable").satisfied_by?(Gem::Version.new("5.1.0"))
    assert requirements.fetch("recording_studio_moveable").satisfied_by?(Gem::Version.new("6.0.0"))
    refute requirements.fetch("recording_studio_moveable").satisfied_by?(Gem::Version.new("7.0.0"))
    refute requirements.fetch("recording_studio_views").satisfied_by?(Gem::Version.new("0.13.0"))
    assert requirements.fetch("recording_studio_views").satisfied_by?(Gem::Version.new("0.14.0"))
    assert requirements.fetch("recording_studio_views").satisfied_by?(Gem::Version.new("1.0.0"))
    refute requirements.fetch("recording_studio_views").satisfied_by?(Gem::Version.new("2.0.0"))
    refute requirements.fetch("recording_studio_publishable").satisfied_by?(Gem::Version.new("0.17.0"))
    assert requirements.fetch("recording_studio_publishable").satisfied_by?(Gem::Version.new("0.18.0"))
    assert requirements.fetch("recording_studio_publishable").satisfied_by?(Gem::Version.new("1.0.0"))
    refute requirements.fetch("recording_studio_publishable").satisfied_by?(Gem::Version.new("2.0.0"))
    refute requirements.fetch("recording_studio_trashable").satisfied_by?(Gem::Version.new("0.16.0"))
    assert requirements.fetch("recording_studio_trashable").satisfied_by?(Gem::Version.new("0.17.0"))
    assert requirements.fetch("recording_studio_trashable").satisfied_by?(Gem::Version.new("1.0.0"))
    refute requirements.fetch("recording_studio_trashable").satisfied_by?(Gem::Version.new("2.0.0"))
    assert_includes gemspec, 'spec.add_dependency "recording_studio_trashable", ">= 0.17.0", "< 2.0"'
    assert_includes gemspec, 'spec.add_dependency "recording_studio_orderable", ">= 0.10.0", "< 2.0"'
    assert_includes gemspec, 'spec.add_dependency "recording_studio_publishable", ">= 0.18.0", "< 2.0"'
    assert_includes gemspec, 'spec.add_dependency "recording_studio_search", ">= 0.14.0", "< 2.0"'
    assert_includes gemspec, 'spec.add_dependency "recording_studio_moveable", ">= 5.0.0", "< 7.0"'
    assert_includes gemspec, 'spec.add_dependency "recording_studio_views", ">= 0.14.0", "< 2.0"'
    refute_match(/add_dependency "recording_studio[^"]*", "~>/, gemspec)
    assert_includes gemspec, 'spec.add_dependency "recording_studio_api", ">= 1.31.0", "< 2.0"'
    refute_includes gemspec, 'spec.add_dependency "recording_studio_user"'
    refute_includes gemspec, "recording_studio_internationalization"
  end

  def test_api_reference_lists_endpoints_for_installers
    reference = File.read(File.expand_path("../docs/api.md", __dir__))

    %w[
      /recording_studio_api/oauth/token
      /recording_studio_api/api/v1/support_pages
      /recording_studio_api/apis/operations/v1/support_centers
      /recording_studio_api/apis/operations/v1/support_sections
      /recording_studio_api/apis/operations/v1/support_sections/:parent_id/pages
      /recording_studio_api/apis/operations/v1/support_pages
      /recording_studio_api/apis/operations/v1/support_pages/:id/actions/move
      /recording_studio_api/apis/operations/v1/support_ticket_close/:id
      /recording_studio_api/apis/operations/v1/metrics/support_tickets/open
      /recording_studio_api/apis/operations/v1/metrics/support_pages/total
    ].each { |path| assert_includes reference, path }

    refute_includes reference, "/recording_studio_api/api/v1/support_sections"

    refute_includes reference, "/recording_studio_api/api/v1/support/search"

    assert_includes reference, "client_credentials"
    assert_includes reference, "SupportPage.search"
    assert_includes reference, "SupportSection.search"
    assert_includes reference, "parent_id"
  end

  def test_api_plan_authorizes_writes_on_admin_root
    plan = File.read(File.expand_path("../docs/api-plan.md", __dir__))

    assert_includes plan, "docs/api.md"
    assert_includes plan, "RecordingStudioAccessible"
    assert_includes plan, "authorize_support!(:edit)"
    assert_includes plan, "AdminRoot"
    assert_includes plan, "Pages.create!"
    assert_includes plan, "Do not add a Support `ApiController`"
  end

  def test_dummy_gemfile_pins_latest_github_release_tags
    gemfile = File.read(File.expand_path("dummy/Gemfile", __dir__))

    assert_includes gemfile, 'github: "bowerbird-app/RecordingStudio", tag: "v7.7.0"'
    assert_includes gemfile, 'github: "bowerbird-app/RecordingStudio_accessible", tag: "v0.50.0"'
    assert_includes gemfile, 'github: "bowerbird-app/RecordingStudio_admin", tag: "v2.19.0"'
    assert_includes gemfile, 'github: "bowerbird-app/RecordingStudio_attachable", tag: "v0.31.0"'
    assert_includes gemfile, 'github: "bowerbird-app/RecordingStudio_cache", tag: "v0.7.0"'
    assert_includes gemfile, 'github: "bowerbird-app/RecordingStudio_users", tag: "v0.33.0"'
    assert_includes gemfile, 'github: "bowerbird-app/RecordingStudio_trashable", tag: "v1.0.1"'
    assert_includes gemfile, 'github: "bowerbird-app/RecordingStudio_orderable", tag: "v0.10.0"'
    assert_includes gemfile, 'github: "bowerbird-app/RecordingStudio_publishable", tag: "v1.1.0"'
    assert_includes gemfile, 'github: "bowerbird-app/RecordingStudio_search", tag: "v0.14.0"'
    assert_includes gemfile, 'github: "bowerbird-app/RecordingStudio_moveable", tag: "v6.0.0"'
    assert_includes gemfile, 'github: "bowerbird-app/RecordingStudio_icons", tag: "v0.4.0"'
    assert_includes gemfile, 'github: "bowerbird-app/RecordingStudio_root_switchable", tag: "v0.16.0"'
    assert_includes gemfile, 'github: "bowerbird-app/RecordingStudio_messages", tag: "v0.49.0"'
    assert_includes gemfile, 'github: "bowerbird-app/RecordingStudio_notifications", tag: "v0.25.0"'
    assert_includes gemfile, 'github: "bowerbird-app/RecordingStudio_notifications_email", tag: "v0.5.4"'
    assert_includes gemfile, 'github: "bowerbird-app/RecordingStudio_Internationalization", tag: "v0.3.0"'
    assert_includes gemfile, 'github: "bowerbird-app/RecordingStudio_api", tag: "v1.31.0"'
    assert_includes gemfile, 'github: "bowerbird-app/RecordingStudio_metrics", tag: "v0.9.0"'
    assert_includes gemfile, 'github: "bowerbird-app/RecordingStudio_logs", tag: "v0.8.0"'
    assert_includes gemfile, 'github: "bowerbird-app/RecordingStudio_views", tag: "v0.14.0"'
    assert_includes gemfile, 'gem "puma", "8.1.2"'
    assert_includes gemfile, 'gem "msgpack", ">= 1.8.7"'
    refute_includes gemfile, "widen_recording_studio_requirement"
    refute_match(/^\s*gem\s+["'].*branch:\s*["']main["']/, gemfile)

    dummy_hooks = File.read(File.expand_path("dummy/config/initializers/recording_studio_support.rb", __dir__))
    assert_includes dummy_hooks, "RecordingStudioSupport.support_team_permission"
    assert_includes dummy_hooks, "authorization_resolver"
    assert_includes dummy_hooks, "authorization_hook"
    assert_includes gemfile, 'github: "bowerbird-app/flatpack", tag: "v0.2.0"'
    assert_includes gemfile, 'gem "view_component", "4.19.0"'
    refute_includes gemfile, "recording_studio/v3.0.0"
    refute_includes gemfile, 'tag: "v0.6.1"'
    refute_includes gemfile, 'tag: "v0.1.171"'
    refute_includes gemfile, 'tag: "v0.1.133"'
    refute_includes gemfile, 'tag: "0.3.1"'
  end

  def test_does_not_ship_copied_core_hooks_or_template_leftovers
    refute File.exist?(File.expand_path("../lib/recording_studio_support/hooks.rb", __dir__))
    refute File.exist?(File.expand_path("../lib/recording_studio_support/services/base_service.rb", __dir__))
    refute File.exist?(File.expand_path("../lib/recording_studio_support/services/example_service.rb", __dir__))
    refute File.exist?(File.expand_path("../lib/recording_studio_support/capabilities/example.rb", __dir__))
    refute File.exist?(File.expand_path("../app/controllers/recording_studio_support/home_controller.rb", __dir__))
    assert File.exist?(File.expand_path("../app/controllers/recording_studio_support/pages_controller.rb", __dir__))
    assert File.exist?(File.expand_path("../app/controllers/recording_studio_support/sections_controller.rb", __dir__))
    assert File.exist?(File.expand_path("../app/models/recording_studio_support/support_section.rb", __dir__))
  end

  def test_support_section_declares_product_label_and_host_root_parent
    source = File.read(File.expand_path("../app/models/recording_studio_support/support_section.rb", __dir__))

    assert_includes source, 'self.table_name = "recording_studio_support_sections"'
    assert_includes source, 'label: "Help section"'
    assert_includes source, "root: false"
    assert_includes source, 'allowed_parent_types: ["RecordingStudioSupport::SupportCenter"]'
    assert_includes source, "RecordingStudio::Capabilities::Trashable.to"
    assert_includes source, "RecordingStudio::Capabilities::Orderable.to"
    assert_includes source, 'allows: ["RecordingStudioSupport::SupportPage"]'
    assert_includes source, "RecordingStudioSearch::Searchable"
    assert_includes source, "searchable backend: :pg_trgm, against: { title: \"A\", slug: \"B\" }"
    refute_includes source, "Capabilities::Attachable"
    refute_includes source, "Capabilities::Publishable"
    refute_includes source, "Capabilities::Moveable"
    refute_includes source, "Recordable"
    refute_match(/label:\s*"[^"]*Recordable/, source)
  end

  def test_support_page_declares_product_label_and_host_root_parent
    source = File.read(File.expand_path("../app/models/recording_studio_support/support_page.rb", __dir__))

    assert_includes source, 'self.table_name = "recording_studio_support_pages"'
    assert_includes source, 'label: "Support page"'
    assert_includes source, "root: false"
    assert_includes source, 'allowed_parent_types: ["RecordingStudioSupport::SupportSection"]'
    refute_includes source, "Capabilities::Attachable"
    assert_includes source, "RecordingStudio::Capabilities::Trashable.to"
    refute_includes source, "Capabilities::Orderable"
    assert_includes source, "RecordingStudio::Capabilities::Moveable.to"
    assert_includes source, "RecordingStudio::Capabilities::Viewable.to"
    assert_includes source, "RecordingStudio::Capabilities::Publishable.to"
    assert_includes source, "RecordingStudioSearch::Searchable"
    assert_includes source, "searchable backend: :pg_trgm, against: { title: \"A\", body: \"D\" }"
    assert_includes source, "public_controller: \"recording_studio_support/public_pages\""
    assert_includes source, "public_action: :show"
    assert_includes source, "public_layout: \"recording_studio/default_layout\""
    assert_includes source, "path: \"/help/:uuid/:slug\""
    refute_includes source, 'allows: ["RecordingStudioAttachable::Attachment"]'
    refute_includes source, "Recordable"
    refute_match(/label:\s*"[^"]*Recordable/, source)
  end

  def test_dummy_app_uses_recording_studio_default_layout
    application_controller_path = File.expand_path("dummy/app/controllers/application_controller.rb", __dir__)
    controller_source = File.read(application_controller_path)
    default_layout = File.read(
      File.expand_path("dummy/app/views/layouts/recording_studio/default_layout.html.erb", __dir__)
    )

    assert_includes controller_source, "recording_studio_layout { devise_controller? ? \"application\" : nil }"
    refute_includes controller_source, "UsesDefaultLayout"
    assert_includes controller_source, "def current_recording"
    refute_match(%r{layout\s+["']recording_studio/}, controller_source)
    assert_includes controller_source, "recording_studio_user/auth"
    refute_includes controller_source, "flat_pack_sidebar"
    assert_includes default_layout, "dummy_document_attributes"
    assert_includes default_layout, "dummy_language_selector"
    assert_includes default_layout, "dummy_content_heading(:title)"
    assert_includes default_layout, "dummy_content_heading(:subtitle)"
    assert_includes default_layout, "dummy_content_heading(:document_title)"
    refute_includes default_layout, "content_for(:subtitle).to_s.strip"
    assert_includes default_layout, "@layer theme, base, components, utilities"
    assert_includes default_layout, 'stylesheet_link_tag "flat_pack/variables"'
    assert_includes default_layout, 'stylesheet_link_tag "flat_pack/application"'
    assert_includes default_layout, 'stylesheet_link_tag "flat_pack/rich_text"'
    assert_includes default_layout, 'stylesheet_link_tag "flat_pack/content_editor"'
    assert_includes default_layout, 'stylesheet_link_tag "tailwind"'
    assert_includes default_layout, "flat_pack_page_nav_tag"
    assert_includes default_layout, "page_nav_button_group"
    assert_includes default_layout, "FlatPack::TopNav::Component.new(padding: :none, size: :lg)"
    assert_includes default_layout, "viewport-fit=cover"
    refute_includes default_layout, "page_nav_secondary_anchor"
    refute_includes default_layout, "FlatPack::PageNav::Component"
    refute_includes default_layout, "floating_top_nav"
    refute_includes default_layout, "mobile_menu_label"
    assert_includes default_layout, "recording_studio_track_views"
    tailwind_source = File.read(File.expand_path("dummy/app/assets/tailwind/application.css", __dir__))
    assert_includes tailwind_source, ".fp-card-hover-strong:hover"
    assert_includes tailwind_source, "--card-hover-strong-shadow"
    assert_includes tailwind_source, "@layer utilities"
    refute File.exist?(File.expand_path("dummy/app/views/layouts/flat_pack_sidebar.html.erb", __dir__))
    refute File.exist?(File.expand_path("dummy/app/views/layouts/flat_pack/_sidebar.html.erb", __dir__))
    refute File.exist?(File.expand_path("dummy/app/views/devise/sessions/new.html.erb", __dir__))
  end

  def test_dummy_login_layout_keeps_flatpack_assets_without_tight_main_offset
    application_layout = File.read(File.expand_path("dummy/app/views/layouts/application.html.erb", __dir__))

    assert_includes application_layout, '<html data-theme="rounded">'
    assert_includes application_layout, "@layer theme, base, components, utilities"
    assert_includes application_layout, 'stylesheet_link_tag "flat_pack/variables"'
    assert_includes application_layout, 'stylesheet_link_tag "flat_pack/application"'
    assert_includes application_layout, 'stylesheet_link_tag "flat_pack/rich_text"'
    assert_includes application_layout, 'stylesheet_link_tag "flat_pack/content_editor"'
    assert_includes application_layout, "javascript_importmap_tags"
    assert_includes application_layout, "FlatPack::Alert::Component"
    assert_includes application_layout, "min-h-screen"
    refute_includes application_layout, "mt-28"
    refute_includes application_layout, "flat_pack_sidebar"
    assert_includes application_layout, "recording_studio_track_views"
  end

  def test_dummy_uses_recording_studio_user_auth
    routes = File.read(File.expand_path("dummy/config/routes.rb", __dir__))
    initializer = File.read(File.expand_path("dummy/config/initializers/recording_studio_user.rb", __dir__))
    recording_studio = File.read(File.expand_path("dummy/config/initializers/recording_studio.rb", __dir__))
    seeds = File.read(File.expand_path("dummy/db/seeds.rb", __dir__))
    gemspec = File.read(File.expand_path("../recording_studio_support.gemspec", __dir__))

    assert_includes routes, "skip: %i[sessions registrations passwords]"
    assert_includes routes, "recording_studio_user_auth_for :users"
    assert_includes routes, "mount RecordingStudioUser::Engine"
    assert_includes routes, "omniauth_callbacks: \"recording_studio_user/omniauth_callbacks\""
    assert_includes initializer, "config.otp_enabled = false"
    assert_includes initializer, 'config.layout = "recording_studio/default_layout"'
    assert_includes recording_studio, '"RecordingStudioUser::People"'
    assert_includes recording_studio, '"RecordingStudioUser::Profile"'
    assert_includes seeds, "RecordingStudioUser.record_profile!"
    assert_includes seeds, "RecordingStudioUser.profile_for"
    assert_includes seeds, "admin@admin.com"
    refute_includes gemspec, "recording_studio_user"

    tailwind_sources = File.read(File.expand_path("dummy/config/initializers/tailwind_gem_sources.rb", __dir__))
    tailwind_css = File.read(File.expand_path("dummy/app/assets/tailwind/application.css", __dir__))
    assert_includes tailwind_sources, "recording_studio_user"
    assert_includes tailwind_css, "vendor/recording_studio_user/app/views"
  end

  def test_dummy_pins_turbo_and_loads_flatpack_js
    application_js = File.read(File.expand_path("dummy/app/javascript/application.js", __dir__))
    controllers_js = File.read(File.expand_path("dummy/app/javascript/controllers/index.js", __dir__))
    importmap = File.read(File.expand_path("dummy/config/importmap.rb", __dir__))

    assert_includes application_js, 'import "@hotwired/turbo-rails"'
    assert_includes application_js, 'import "controllers"'
    refute_includes application_js, 'import { application } from "controllers/application"'
    assert_includes importmap, 'pin "@hotwired/turbo-rails", to: "turbo.min.js"'
    assert_includes importmap, "flat_pack/tiptap"
    assert_includes importmap, 'pin "controllers/flat_pack/tiptap_controller"'
    assert_includes importmap, 'pin "@tiptap/core"'
    assert_includes importmap, 'pin "@tiptap/starter-kit"'
    assert_includes controllers_js, "eagerLoadControllersFrom"
    assert_includes controllers_js, 'from "controllers/flat_pack/tiptap_controller"'
    assert_includes controllers_js, 'application.register("flat-pack--tiptap", TiptapController)'
    assert_includes importmap, "controllers/recording_studio_support"
    assert_includes controllers_js, 'eagerLoadControllersFrom("controllers/recording_studio_support"'
    assert_includes importmap, "controllers/recording_studio_search"
    assert_includes controllers_js, 'eagerLoadControllersFrom("controllers/recording_studio_search"'
  end

  def test_dummy_default_layout_head_does_not_inject_host_chrome
    head_path = File.expand_path("dummy/app/views/recording_studio/_default_layout_head.html.erb", __dir__)
    default_layout_head = File.read(head_path)

    refute_includes default_layout_head, 'stylesheet_link_tag "flat_pack/application"'
    refute_includes default_layout_head, "recording_studio_root_switch_dropdown"
    refute_includes default_layout_head, "recording_studio_page_nav_right"
    refute_includes default_layout_head, "user_signed_in?"
    refute_includes default_layout_head, "Sign out"
    refute_includes default_layout_head, "destroy_user_session_path"
    refute_includes default_layout_head, "dummy_page_nav"
  end

  def test_dummy_tailwind_keeps_flatpack_theme_selection_in_flatpack
    tailwind_source = File.read(File.expand_path("dummy/app/assets/tailwind/application.css", __dir__))

    assert_includes tailwind_source, "../../../vendor/bundle/**/flatpack/app/components/**/*.{rb,erb}"
    assert_includes tailwind_source, "flatpack-*/app/components/**/*.{rb,erb}"
    assert_includes tailwind_source, "../../../vendor/bundle/**/recording_studio/app/views/**/*.erb"
    assert_includes tailwind_source, "recordingstudio-*/app/views/**/*.erb"
    assert_includes tailwind_source, "../../../vendor/flat_pack/app/components/**/*.rb"
    assert_includes tailwind_source, "RecordingStudio_users"
    assert_includes tailwind_source, "recording_studio_user"
    assert_includes tailwind_source, "home/*/.local/share/mise/installs/ruby"
    refute_includes tailwind_source, "@theme"
    refute_includes tailwind_source, ":root {"
    refute_includes tailwind_source, "--color-fp-primary"
  end

  def test_recording_studio_registers_support_page_with_strict_declarations
    initializer_path = File.expand_path("dummy/config/initializers/recording_studio.rb", __dir__)
    initializer_source = File.read(initializer_path)

    assert_includes initializer_source, "config.require_recordable_declarations = true"
    assert_includes initializer_source, "config.authorize_write = ->(**) { true }"
    refute_includes initializer_source, "allow_unauthorized_writes"

    admin_initializer = File.read(File.expand_path("dummy/config/initializers/recording_studio_admin.rb", __dir__))
    assert_includes admin_initializer, "access_recording_resolver"
    refute_includes admin_initializer, "site_admin_recording_resolver"

    accessible_initializer = File.read(
      File.expand_path("dummy/config/initializers/recording_studio_accessible.rb", __dir__)
    )
    assert_includes accessible_initializer, "config.admin_root_resolver"

    users_initializer = File.read(File.expand_path("dummy/config/initializers/recording_studio_user.rb", __dir__))
    assert_includes users_initializer, "config.minimum_password_length = 8"

    seeds = File.read(File.expand_path("dummy/db/seeds.rb", __dir__))
    assert_includes seeds, "RecordingStudio.create_root_recording!"
    refute_includes seeds, "RecordingStudio.root_recording_for"

    events_migration = File.expand_path(
      "dummy/db/migrate/20261114090000_add_root_recording_id_to_recording_studio_events.rb",
      __dir__
    )
    assert File.exist?(events_migration)
    assert_includes File.read(events_migration), ":root_recording_id"
    assert_includes initializer_source, '"RecordingStudioSupport::SupportSection"'
    assert_includes initializer_source, '"RecordingStudioSupport::SupportPage"'
    assert_includes initializer_source, '"RecordingStudioSupport::SupportCenter"'
    assert_includes initializer_source, '"RecordingStudioSupport::SupportTicket"'
    assert_includes initializer_source, '"RecordingStudioUser::People"'
    assert_includes initializer_source, '"RecordingStudioUser::Profile"'
    assert_includes initializer_source, '"RecordingStudioAttachable::Attachment"'
    refute_includes initializer_source, '"RecordingStudioAttachable::Library"'
    refute_includes initializer_source, '"RecordingStudioAttachable::Placement"'
    assert_includes initializer_source, '"RecordingStudioPublishable::Publishable"'
    assert_includes initializer_source, '"RecordingStudio::Access"'
    assert_includes initializer_source, '"RecordingStudioApi::ApiClient"'
    assert_includes initializer_source, '"RecordingStudioApi::AdminApi"'
    assert_includes initializer_source, '"AdminRoot"'
    refute_includes initializer_source, "config.include_children"
    refute_includes initializer_source, "config.features."
    refute_includes initializer_source, "v3"
  end

  def test_dummy_readme_explains_dummy_app_purpose
    readme_path = File.expand_path("dummy/README.md", __dir__)
    readme_source = File.read(readme_path)

    assert_includes readme_source, "This Rails app exists to prove Recording Studio Support"
    assert_includes readme_source, "/recording_studio"
    assert_includes readme_source, "/support"
    assert_includes readme_source, "/help"
    assert_includes readme_source, "instant_search"
    assert_includes readme_source, "/admin"
    assert_includes readme_source, "/recording_studio_api"
    assert_includes readme_source, "redirects to `/`"
    assert_includes readme_source, "flat-pack--tiptap"
    assert_includes readme_source, '<html data-theme="rounded">'
    assert_includes readme_source, "Continue with email"
    assert_includes readme_source, "/users/sign_in/password"
    assert_includes readme_source, "recording_studio_user/auth"
    refute_includes readme_source, "flat_pack_sidebar"
    refute_includes readme_source, "/docs/"
  end

  def test_product_readme_is_the_support_guide
    readme = File.read(File.expand_path("../README.md", __dir__))

    assert_includes readme, "Recording Studio Support"
    assert_includes readme, "v7.7.0"
    assert_includes readme, "v0.31.0"
    assert_includes readme, "v0.50.0"
    assert_includes readme, "0.2.0"
    assert_includes readme, "SupportCenter"
    assert_includes readme, "v0.31.0"
    assert_includes readme, "messages_panel_right_header"
    assert_includes readme, "parent_root_type"
    assert_includes readme, "v0.31.0"
    assert_includes readme, "Support page"
    assert_includes readme, "SupportSection"
    assert_includes readme, "Help section"
    assert_includes readme, "Moveable"
    assert_includes readme, "tag: \"v2.19.0\""
    assert_includes readme, "/admin/support"
    assert_includes readme, "docs/api.md"
    assert_includes readme, "recording_studio_metrics"
    assert_includes readme, "v0.9.0"
    assert_includes readme, "docs/api-plan.md"
    assert_includes readme, "recording_studio_api"
    assert_includes readme, "/recording_studio_api/api/v1/support_pages"
    assert_includes readme, "help_title"
    assert_includes readme, "flat-pack--tiptap"
    assert_includes readme, "section :support"
    assert_includes readme, "recording_studio_user"
    assert_includes readme, "/users/sign_in/password"
    refute_includes readme, "RecordingStudio::Capabilities::Attachable.to"
    assert_includes readme, "RecordingStudio::Capabilities::Publishable.to"
    assert_includes readme, "tag: \"v0.10.0\""
    assert_includes readme, "tag: \"v0.14.0\""
    assert_includes readme, "tag: \"v0.9.0\""
    assert_includes readme, "tag: \"v1.0.1\""
    assert_includes readme, "tag: \"v0.25.0\""
    assert_includes readme, "tag: \"v0.8.0\""
    assert_includes readme, "tag: \"v6.0.0\""
    assert_includes readme, "v0.7.0"
    assert_includes readme, "/help"
    assert_includes readme, "instant_search_field"
    assert_includes readme, "RecordingStudioSearch::Engine"
    assert_includes readme, 'tag: "v0.14.0"'
    assert_includes readme, "recording_studio_search"
    assert_includes readme, 'public_layout: "recording_studio/default_layout"'
    assert_includes readme, "recording_studio.support"
    assert_includes readme, "Support team screens are translatable"
    assert_includes readme, "site-admin hub stays English"
    refute_includes readme, "Admin Support screens stay English"
    assert_includes readme, "Internationalization"
    assert_includes readme, '<html data-theme="rounded">'
    assert_includes readme, "config.help_title"
    refute_includes readme, 'public_layout: "recording_studio_publishable/application"'
    refute_includes readme, "v3 declarations"
    refute_includes readme, "RecordingStudio v3"
    refute_includes readme, "ExampleService"
    refute_includes readme, "internal template"
    refute_includes readme, "recording_studio/v3.0.0"
  end

  def test_dummy_home_page_is_a_host_not_the_product
    view_path = File.expand_path("dummy/app/views/home/index.html.erb", __dir__)
    view_source = File.read(view_path)

    assert_includes view_source, 't("dummy.home.title")'
    assert_includes view_source, "FlatPack::Card::Component"
    assert_includes view_source, 't("dummy.home.open_help")'
    assert_includes view_source, "flat_pack_page_nav"
    refute_includes view_source, "dummy_page_nav"
    refute_includes view_source, "Sign out"
    refute_includes view_source, "recording_studio_root_switch_dropdown"
    refute_includes view_source, "Template Demo"
    refute_includes view_source, "FlatPack::Breadcrumb::Component"
  end

  def test_dummy_does_not_ship_starter_docs
    refute File.exist?(File.expand_path("dummy/app/controllers/docs_controller.rb", __dir__))
    assert_empty Dir[File.expand_path("dummy/app/views/docs/**/*.erb", __dir__)]
  end

  def test_engine_ships_authenticated_support_pages
    refute File.exist?(File.expand_path("../app/views/recording_studio_support/home/index.html.erb", __dir__))
    assert File.exist?(File.expand_path("../app/views/recording_studio_support/sections/index.html.erb", __dir__))
    assert File.exist?(File.expand_path("../app/views/recording_studio_support/pages/show.html.erb", __dir__))
    assert File.exist?(File.expand_path("../app/views/recording_studio_support/pages/new.html.erb", __dir__))
    assert File.exist?(File.expand_path("../app/views/recording_studio_support/pages/edit.html.erb", __dir__))
    assert File.exist?(File.expand_path("../app/views/recording_studio_support/public_pages/index.html.erb", __dir__))
    assert File.exist?(File.expand_path("../app/views/recording_studio_support/public_pages/show.html.erb", __dir__))
    assert File.exist?(File.expand_path("../app/views/recording_studio_support/public_sections/show.html.erb", __dir__))

    routes = File.read(File.expand_path("../config/routes.rb", __dir__))
    assert_includes routes, "RecordingStudioSupport::Engine.routes.draw"
    assert_includes routes, "resources :pages"
    assert_includes routes, "resources :sections"
    assert_includes routes, 'post "uploads"'
  end

  def test_dummy_defaults_to_studio_workspace_for_help_pages
    initializer = File.read(File.expand_path("dummy/config/initializers/recording_studio_root_switchable.rb", __dir__))

    assert_includes initializer, "Studio Workspace"
    assert_includes initializer, "default_root"
  end

  def test_engine_ships_admin_support_section
    admin = File.read(File.expand_path("../lib/recording_studio_support/admin.rb", __dir__))
    section = File.read(File.expand_path("../lib/recording_studio_support/admin/section.rb", __dir__))

    assert_includes admin, "RecordingStudioAdmin.register_section"
    assert_includes section, 'key "support"'
    assert_includes section, "configuration.admin_help_title"
    assert_includes section, "configuration.admin_help_subtitle"
    refute_includes section, "recordable"

    screen = File.read(File.expand_path("../lib/recording_studio_support/admin/pages_screen.rb", __dir__))
    sections_screen = File.read(File.expand_path("../lib/recording_studio_support/admin/sections_screen.rb", __dir__))
    assert_includes screen, 'key "support_pages"'
    assert_includes screen, "button :new_page"
    assert_includes screen, "action :edit"
    assert_includes screen, "column :status"
    refute_includes screen, "action :open"
    assert_includes sections_screen, "column :page_count"
    assert_includes sections_screen, 'title: "Count"'
    refute_includes sections_screen, "1 page"
    refute_includes sections_screen, "pages"
    assert_includes admin, "register_screen(SectionsScreen)"
    assert_includes admin, "register_screen(OpenTicketsScreen)"
    assert_includes admin, "register_screen(TimeToCloseScreen)"
    assert_includes admin, "register_screen(HelpPageViewsScreen)"
    assert_includes admin, "Widgets::ALL.each { |widget| RecordingStudioAdmin.register_widget(widget) }"

    admin_dir = File.expand_path("../lib/recording_studio_support/admin", __dir__)
    tickets_screen = File.read("#{admin_dir}/open_tickets_screen.rb")
    duration_axis = File.read("#{admin_dir}/duration_axis.rb")
    widgets = File.read("#{admin_dir}/widgets.rb")
    assert_includes tickets_screen, "Tickets.current"
    assert_includes tickets_screen, 'where(status: "open")'
    assert_includes duration_axis, '[60, "minutes"]'
    assert_includes duration_axis, "{ x: point_x(point), y: y.nil? ? nil : axis_number(y.to_f / divisor) }"
    assert_includes widgets, "DurationAxis.series"
    refute_includes widgets, "unassigned"
    assert_includes widgets, "{ xaxis: { labels: { show: false } } }"
    close_screen = File.read("#{admin_dir}/time_to_close_screen.rb")
    views_screen = File.read("#{admin_dir}/help_page_views_screen.rb")
    assert_includes views_screen, "HelpPageViews.relation"
    assert_includes close_screen, "filter_presentation :inline"
    assert_includes close_screen, "filter :date_range, field: :resolved_at, default: :last_30_days"
    assert_includes close_screen, "filter :group_by, values: ChartFilters::GROUPS, default: :day"
    assert_includes views_screen, "filter_presentation :inline"
    assert_includes views_screen, "filter :date_range, field: :created_at, default: :last_30_days"
    assert_includes views_screen, "filter :group_by, values: ChartFilters::GROUPS, default: :day"
    refute_includes close_screen, "filter_presentation :modal"
    refute_includes views_screen, "filter_presentation :modal"
  end

  def test_dummy_mounts_support_and_admin
    routes = File.read(File.expand_path("dummy/config/routes.rb", __dir__))

    assert_includes routes, "mount RecordingStudioInternationalization::Engine"
    assert_includes routes, 'at: "/recording_studio_internationalization"'
    assert_includes routes, 'mount RecordingStudioSupport::Engine, at: "/admin/support"'
    assert_includes routes, 'get "/support", to: redirect("/admin")'
    assert_includes routes, "recording_studio_admin_for :admin, at: \"/admin\", root_section: :support"
    assert_includes routes, 'mount RecordingStudioAccessible::Engine, at: "/admin/access"'
    assert_includes routes, 'mount RecordingStudioApi::Engine, at: "/recording_studio_api"'
    assert_includes routes, 'mount RecordingStudioPublishable::Engine, at: "/"'
    assert_includes routes, "RecordingStudioSupport::PublicPagesController.action(:index)"
    assert_includes routes, 'get "/help"'
    assert_includes routes, "PublicSectionsController"
    assert_includes routes, "PublicInstantSearchesController"
    assert_includes routes, 'mount RecordingStudioSearch::Engine, at: "/recording_studio_search"'
    assert_includes routes, 'mount RecordingStudioViews::Engine, at: "/recording_studio_views"'
    assert_includes routes, 'mount RecordingStudioMoveable::Engine, at: "/recording_studio_moveable"'
    assert_includes routes, "recording_studio_user_auth_for :users"
    assert_includes routes, "mount RecordingStudioUser::Engine"
  end

  def test_dummy_folder_and_page_do_not_opt_into_support_mixins
    folder_source = File.read(File.expand_path("dummy/app/models/folder.rb", __dir__))
    page_source = File.read(File.expand_path("dummy/app/models/page.rb", __dir__))

    refute_includes folder_source, "Capabilities::Attachable"
    refute_includes folder_source, "Capabilities::Trashable"
    refute_includes folder_source, "Capabilities::Orderable"
    refute_includes folder_source, "Capabilities::Publishable"
    refute_includes folder_source, "Capabilities::Moveable"
    refute_includes page_source, "Capabilities::Attachable"
    refute_includes page_source, "Capabilities::Trashable"
    refute_includes page_source, "Capabilities::Orderable"
    refute_includes page_source, "Capabilities::Publishable"
    refute_includes page_source, "Capabilities::Moveable"
  end
end
