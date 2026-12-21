# frozen_string_literal: true

require "test_helper"

class PagesTest < Minitest::Test
  def test_support_page_type_is_the_one_product_type
    assert_equal "RecordingStudioSupport::SupportPage", RecordingStudioSupport::Pages::SUPPORT_PAGE_TYPE
    assert_equal "RecordingStudioSupport::SupportSection",
                 RecordingStudioSupport::Sections::SUPPORT_SECTION_TYPE
  end

  def test_pages_helpers_exist
    %i[for_root for_section find_for_root! find_kept! create! revise! trash! move! recording_for
       public_indexable public_for_section for_public_sections related_public_for
       kept_count_by_section public_count_by_section
       default_section_for section_for].each do |method_name|
      assert RecordingStudioSupport::Pages.respond_to?(method_name), "expected Pages.#{method_name}"
    end
  end

  def test_index_view_uses_flatpack_search
    index = File.read(File.expand_path("../app/views/recording_studio_support/sections/index.html.erb", __dir__))
    search = File.read(
      File.expand_path("../app/views/recording_studio_support/shared/_search.html.erb", __dir__)
    )
    public_index = File.read(
      File.expand_path("../app/views/recording_studio_support/public_pages/index.html.erb", __dir__)
    )

    assert_includes index, 'render "recording_studio_support/shared/search"'
    assert_includes search, "FlatPack::Search::Component"
    assert_includes search, 'name: "q"'
    assert_includes search, 'local_assigns.fetch(:placeholder, support_t("help.search_placeholder"))'
    assert_includes search, "max_width: :none"
    assert_includes search, 'class: "w-full"'
    refute_includes search, "--search-input-background-color"
    refute_includes search, "--search-input-border-color"
    refute_includes search, "--search-padding-"
    assert_includes search, "local_assigns.fetch(:size, :md)"
    assert_includes search, "size: size"
    assert_includes search, "round: true"
    refute_includes search, "prominent"
    refute_includes search, "[&_input]:py-3.5"
    assert_includes public_index, "size: :lg"
    refute_includes public_index, "prominent"
    assert_includes public_index, "support_page_chrome"
    assert_includes public_index, 'render "recording_studio_support/shared/page_search"'
    assert_includes public_index, 'render "recording_studio_support/public_pages/results"'
    assert_includes public_index, "InstantPages::FRAME_ID"
    assert_includes index, "Nothing matches that"
    refute_includes index, "Elasticsearch"
    refute_includes index, "searchkick"
    refute_includes index, "SearchPage"
    assert_includes index, "New page"
    assert_includes index, "new_page_path"
    assert_includes index, "New section"
    assert_includes index, "new_section_path"
    assert_includes index, "can_edit_support_pages?"
  end

  def test_section_and_page_lists_wrap_list_in_card
    engine_index = File.read(File.expand_path("../app/views/recording_studio_support/sections/index.html.erb", __dir__))
    public_index = File.read(
      File.expand_path("../app/views/recording_studio_support/public_pages/_results.html.erb", __dir__)
    )
    engine_show = File.read(File.expand_path("../app/views/recording_studio_support/sections/show.html.erb", __dir__))
    public_show = File.read(
      File.expand_path("../app/views/recording_studio_support/public_sections/show.html.erb", __dir__)
    )
    list = File.read(
      File.expand_path("../app/views/recording_studio_support/shared/_link_list.html.erb", __dir__)
    )
    section_pages = File.read(
      File.expand_path("../app/views/recording_studio_support/shared/_section_pages.html.erb", __dir__)
    )
    helper = File.read(
      File.expand_path("../app/helpers/recording_studio_support/application_helper.rb", __dir__)
    )
    article_cards = File.read(
      File.expand_path("../app/views/recording_studio_support/shared/_article_cards.html.erb", __dir__)
    )

    assert_includes engine_index, "support_page_count_badge"
    refute_includes public_index, "support_page_count_badge"
    assert_includes public_index, "support_article_count_label"
    assert_includes public_index, "support_section_icon"
    assert_includes public_index, "support_section_icon_name"
    assert_includes public_index, "flex items-start gap-3"
    [engine_show, public_show].each do |show|
      refute_includes show, "support_page_count_badge"
    end
    refute_includes public_show, "support_published_badge"
    refute_includes engine_show, "support_published_badge"
    assert_includes helper, "support_page_status_badge"
    assert_includes section_pages, "support_page_search_items"
    assert_includes engine_show, "can_edit_support_pages?"
    refute_includes engine_show, "current_support_actor.present?"

    assert_includes engine_show, 'render "recording_studio_support/shared/page_search"'
    assert_includes engine_show, "instant_search_section_path"
    assert_includes engine_show, "InstantPages::FRAME_ID"
    assert_includes public_show, 'render "recording_studio_support/shared/page_search"'
    assert_includes public_show, "support_public_section_instant_search_path"
    assert_includes public_show, "InstantPages::FRAME_ID"
    assert_includes public_show, "article_cards"

    assert_includes engine_index, 'render "recording_studio_support/shared/link_list"'
    assert_includes engine_show, 'render "recording_studio_support/shared/section_pages"'
    assert_includes section_pages, 'render "recording_studio_support/shared/link_list"'

    [engine_index, engine_show].each do |view|
      refute_includes view, "FlatPack::Card::Component"
      refute_includes view, 'text: "Read"'
      refute_includes view, 'text: "Open"'
    end

    refute_includes public_index, 'render "recording_studio_support/shared/link_list"'
    assert_includes public_index, "FlatPack::Grid::Component"
    assert_includes public_index, "FlatPack::Card::Component"
    assert_includes public_index, "background: :default"
    assert_includes public_index, "border: :default"
    assert_includes public_index, "shadow: :sm"
    assert_includes public_index, "clickable: true"
    assert_includes public_index, "hover: :strong"
    assert_includes public_index, "padding: :lg"
    assert_includes public_index, "gap: :lg"
    assert_includes public_index, "cols: 3"
    refute_includes public_index, "cols: 1"
    refute_includes public_index, "style: :interactive"
    refute_includes public_index, "theme:"
    assert_includes public_index, "card.body(padding: :lg)"
    refute_includes public_index, "style: :elevated"
    refute_includes public_index, "card.header"
    refute_includes public_index, "support_public_help_subtitle"
    refute_includes public_index, "square_rows"
    refute_includes public_index, 'text: "Read"'
    refute_includes public_index, 'text: "Open"'

    refute_includes public_show, "FlatPack::Breadcrumb::Component"
    assert_includes public_show, "support_public_section_page_nav"
    assert_includes public_show, "article_cards"
    assert_includes public_show, "size: :lg"
    refute_includes public_show, "support_public_contact_href"
    refute_includes public_show, "FlatPack::Card::Component"
    assert_includes article_cards, "FlatPack::Grid::Component"
    assert_includes article_cards, "FlatPack::Timestamp::Component"
    assert_includes article_cards, "hover: :strong"
    assert_includes article_cards, "background: :default"
    assert_includes article_cards, "border: :default"
    assert_includes article_cards, "shadow: :sm"
    refute_includes article_cards, "style: :interactive"
    refute_includes article_cards, "theme:"
    assert_includes article_cards, "gap: :lg"
    assert_includes article_cards, "card.body(padding: :lg)"
    assert_includes article_cards, "public_contact_card"
    assert_includes article_cards, "support_public_contact_link_data"
    assert_includes article_cards, "mt-10"
    assert_includes article_cards, "support_public_search_empty_description"
    assert_includes article_cards, "FlatPack::Link::Component"
    assert_includes article_cards, "underline"
    refute_includes article_cards, "empty.slot"
    refute_includes article_cards, "gap-10"
    refute_includes article_cards, "hover: :subtle"
    refute_includes article_cards, "style: :elevated"
    refute_includes article_cards, "gap: :sm"
    refute_includes public_show, 'render "recording_studio_support/shared/link_list"'
    refute_includes public_show, 'text: "Read"'
    refute_includes public_show, 'text: "Open"'
    refute_includes public_show, "page_nav_anchor_url"

    assert_includes list, "FlatPack::Card::Component"
    assert_includes list, "card.body"
    assert_includes list, "padding:"
    assert_includes list, "FlatPack::List::Component"
    assert_includes list, "FlatPack::List::Item"
    assert_includes list, "support_list_chevron"
    assert_includes list, 'turbo_frame: "_top"'
    assert_includes list, "square_rows"
    assert_includes list, "[&>*]:rounded-none"
    refute_includes list, "card.header"
    refute_match(/List::Component\.new\([^)]*border:/, list)
    refute_includes list, 'text: "Read"'
    refute_includes list, 'text: "Open"'

    refute_includes engine_index, "square_rows"
  end

  def test_owner_preview_has_no_edit
    show = File.read(File.expand_path("../app/views/recording_studio_support/pages/show.html.erb", __dir__))

    refute_includes show, "edit_page_path"
    refute_includes show, 'text: "Edit"'
    assert_includes show, "RecordingStudioPublishable::QuickActions::Component"
    assert_includes show, 'icon: "trash"'
    assert_includes show, "icon_only: true"
    refute_includes show, "View now"
    refute_includes show, "This page is live."
    refute_includes show, "FlatPack::Alert::Component"
    refute_includes show, 'text: live ? "Live" : "Draft"'
    refute_includes show, "support_publish_path"
  end

  def test_public_index_uses_indexable_pages_not_copied_logic
    pages = File.read(File.expand_path("../lib/recording_studio_support/pages/lookups.rb", __dir__))
    pages_api = File.read(File.expand_path("../lib/recording_studio_support/pages.rb", __dir__))
    counts = File.read(File.expand_path("../lib/recording_studio_support/pages/counts.rb", __dir__))
    visibility = File.read(
      File.expand_path("../lib/recording_studio_support/pages/customer_visibility.rb", __dir__)
    )
    public_index = File.read(
      File.expand_path("../app/views/recording_studio_support/public_pages/index.html.erb", __dir__)
    )
    support_page = File.read(File.expand_path("../app/models/recording_studio_support/support_page.rb", __dir__))

    assert_includes visibility, "SupportPage.published"
    assert_includes visibility, "RecordingStudioViews.configuration.tracking_access_action"
    assert_includes visibility, "RecordingStudioAccessible.authorized_action?"
    refute_includes visibility, "AudienceAuthorization"
    refute_includes visibility, "AudienceResolver"
    refute_includes pages_api, "CUSTOMER_VIEW_ACTION"
    refute_includes visibility, ':"recording_studio_views.view"'
    assert_includes visibility, "ids: nil"
    assert_includes counts, "customer_visible_pages(ids: candidate_ids)"
    assert_includes pages, "customer_visible_pages(actor: actor, ids: page_ids)"
    assert_includes pages, "customer_visible_pages"
    refute_includes pages, "SupportPage.indexable"
    refute_includes visibility, "SupportPage.indexable"
    assert_includes pages, "def public_indexable(query: nil"
    assert_includes pages, "def public_for_section"
    assert_includes pages, "def for_public_sections(query: nil"
    assert_includes pages, "Sections.kept.select(:id)"
    assert_includes pages, "def related_public_for"
    assert_includes pages, ".distinct.reorder(:title)"
    assert_includes pages, "SupportPage.search(term, unscoped: true)"
    assert_includes pages, "relation.search(term, unscoped: true)"
    refute_includes pages, "ILIKE"

    sections = File.read(File.expand_path("../lib/recording_studio_support/sections.rb", __dir__))
    support_section = File.read(
      File.expand_path("../app/models/recording_studio_support/support_section.rb", __dir__)
    )
    assert_includes sections, "SupportSection.search(term, unscoped: true)"
    refute_includes sections, "ILIKE"
    assert_includes support_section, "RecordingStudioSearch::Searchable"
    assert_includes support_section, "searchable backend: :pg_trgm, against: { title: \"A\", slug: \"B\" }"
    refute_includes pages, "meta_robots"
    refute_includes pages, "noindex"
    results = File.read(
      File.expand_path("../app/views/recording_studio_support/public_pages/_results.html.erb", __dir__)
    )
    article_cards = File.read(
      File.expand_path("../app/views/recording_studio_support/shared/_article_cards.html.erb", __dir__)
    )

    assert_includes public_index, 'render "recording_studio_support/shared/page_search"'
    assert_includes public_index, "support_public_help_title"
    assert_includes results, "article_cards"
    assert_includes results, "FlatPack::Card::Component"
    assert_includes results, "support_article_count_label"
    assert_includes results, "support_section_icon"
    assert_includes article_cards, "article[:section]"
    refute_includes results, 'render "recording_studio_support/shared/link_list"'
    refute_includes public_index, 'text: "Read"'
    refute_includes public_index, "recordable"
    refute_includes results, "recordable"
    assert_includes support_page, "RecordingStudio::Capabilities::Publishable.to"
    assert_includes support_page, "RecordingStudio::Capabilities::Moveable.to"
    refute_includes support_page, "Capabilities::Attachable"
    refute_includes support_page, "Capabilities::Orderable"
  end

  def test_user_messages_new_and_show_omit_hardcoded_close
    show = File.read(
      File.expand_path("../app/views/recording_studio_support/user_messages/show.html.erb", __dir__)
    )
    index = File.read(
      File.expand_path("../app/views/recording_studio_support/user_messages/index.html.erb", __dir__)
    )
    new_page = File.read(
      File.expand_path("../app/views/recording_studio_support/user_messages/new.html.erb", __dir__)
    )

    assert_includes show, "back_href: help_messages_path_for"
    assert_includes show, "back_tooltip: support_t(\"messages.title\")"
    assert_includes new_page, "back_href: help_new_chat_back_href"
    assert_includes new_page, "back_tooltip: help_new_chat_back_tooltip"
    assert_includes new_page, "href: help_new_chat_back_href"

    [show, new_page].each do |source|
      refute_includes source, "anchor_href"
      refute_includes source, "anchor_tooltip"
      refute_includes source, "messages.new.close"
    end

    refute_includes index, "anchor_href"
    refute_includes index, "messages.empty_title"
  end

  def test_public_show_is_a_simple_article
    show = File.read(File.expand_path("../app/views/recording_studio_support/public_pages/show.html.erb", __dir__))
    body_helper = File.read(
      File.expand_path("../app/helpers/recording_studio_support/body_helper.rb", __dir__)
    )

    assert_includes show, "FlatPack::Badge::Component"
    assert_includes show, "size: :lg"
    assert_includes show, 'class="w-fit"'
    refute_includes show, "FlatPack::PageTitle::Component"
    assert_includes show, "support_page_chrome"
    assert_includes show, "main_app.public_help_section_path"
    assert_includes show, "main_app.public_help_path"
    assert_includes show, "support_public_section_slug"
    refute_includes show, "support_public_section_path"
    assert_includes show, "items-start"
    refute_includes show, "items-center"
    refute_includes show, "text-center"
    assert_includes show, "subtitle: support_page_updated_on(@updated_at)"
    refute_includes show, "FlatPack::Timestamp::Component"
    refute_includes show, "timestamp: nil"
    refute_includes show, "subtitle: @page.description"
    assert_includes show, "FlatPack::Content::Component"
    assert_includes show, '"mt-8 mb-8 pb-8"'
    assert_includes show, "support_page_body_html"
    refute_includes show, "support_page_body_class"
    refute_includes show, "flat-pack-content-editor-content"
    assert_includes show, "publishable_preview_badge"
    assert_includes show, "support_public_page_seo"
    assert_includes show, 'anchor_icon: "home"'
    refute_includes show, "page_nav_secondary_anchor"
    assert_includes show, '"home"'
    assert_includes show, 'support_t("help.home")'
    assert_includes show, "gap-1.5"
    refute_includes show, 'class: "text-sm text-[var(--surface-muted-content-color)]"'
    refute_includes show, "size: :sm"
    refute_includes show, "size: :md"
    refute_includes show, "Related"
    refute_includes show, 'render "recording_studio_support/shared/link_list"'
    refute_includes show, "FlatPack::SectionTitle::Component"
    refute_includes show, "page_nav_anchor_url"
    refute_includes show, "Pictures"
    refute_includes show, "This page is live"
    refute_includes show, "Not live yet"
    refute_includes show, "FlatPack::Alert::Component"
    refute_includes show, 'text: "Edit"'
    refute_includes show, "Move to trash"
    refute_includes show, "support_visible_images"
    assert_includes show, "public_contact_card"
    refute_includes show, "FlatPack::Card::Component"
    refute_includes show, "support_public_contact_href"
    refute_includes show, "support_public_contact_label"
    refute_includes show, "support_public_contact_prompt"

    assert_includes body_helper, "ARTICLE_BODY_CLASS"
    assert_includes body_helper, "ARTICLE_IMAGE_STYLE"
    assert_includes body_helper, "support_body_image"
    assert_includes body_helper, "content_tag(:figure"
    assert_includes body_helper, "flat-pack-content-editor-content"
    assert_includes body_helper, "support_page_body_class"
    assert_includes body_helper, "FlatPack::List::Component"
    assert_includes body_helper, "flat-pack-list-item-marker"
    assert_includes body_helper, 'ordered: node.name == "ol"'
    assert_includes body_helper, "spacing: :dense"
    assert_includes body_helper, "ARTICLE_LIST_ITEM_CLASS"
    refute_includes body_helper, "FlatPack::List::Item"
    assert_includes body_helper, "blockquote"
    assert_includes body_helper, 'class: "not-prose"'
    refute_includes body_helper, "surface-muted-content-color"
    refute_includes body_helper, "opacity-75"
    refute_includes body_helper, "prose max-w-none"
  end

  def test_page_form_uses_rich_text_uploads
    form = File.read(File.expand_path("../app/views/recording_studio_support/pages/_form.html.erb", __dir__))
    actions = File.read(
      File.expand_path("../app/views/recording_studio_support/shared/_form_actions.html.erb", __dir__)
    )

    assert_includes form, 'name: "page[description]"'
    assert_includes form, 'support_t("pages.description")'
    assert_includes form, "recording_studio_support/shared/icon_field"
    assert_includes form, 'scope: "page"'
    assert_includes form, "FlatPack::Collapse::Component"
    assert_includes form, 'support_t("pages.advanced")'
    refute_includes form, "border: false"
    assert_includes form, "preset: :content"
    assert_includes form, 'placeholder: support_t("pages.body_placeholder")'
    assert_includes form, "uploads: { url: uploads_path }"
    assert_includes form, "image"
    refute_includes form, "uploads: false"
    assert_includes actions, 'support_t("actions.save")'
    assert_includes actions, 'support_t("messages.new.cancel")'
    refute_includes actions, "ButtonGroup"
    refute_includes actions, "w-full"
  end

  def test_section_form_accepts_heroicon_name
    form = File.read(File.expand_path("../app/views/recording_studio_support/sections/_form.html.erb", __dir__))
    controller = File.read(
      File.expand_path("../app/controllers/recording_studio_support/sections_controller.rb", __dir__)
    )
    sections = File.read(File.expand_path("../lib/recording_studio_support/sections.rb", __dir__))
    model = File.read(File.expand_path("../app/models/recording_studio_support/support_section.rb", __dir__))
    icon_field = File.read(
      File.expand_path("../app/views/recording_studio_support/shared/_icon_field.html.erb", __dir__)
    )

    assert_includes form, "recording_studio_support/shared/icon_field"
    assert_includes form, 'scope: "section"'
    assert_includes icon_field, 'support_t("icons.label")'
    assert_includes icon_field, "items-start gap-3"
    refute_includes icon_field, "h-11 w-11"
    assert_includes icon_field, 'support_t("icons.help")'
    assert_includes icon_field, "recording-studio-support--icon-preview"
    assert_includes icon_field, "icon_preview_path"
    assert_includes icon_field, "icon_preview_frame"
    refute_includes icon_field, 'label: "Icon"'
    refute_includes icon_field, "items-end"
    assert_includes controller, "permit(:title, :icon)"
    assert_includes controller, "icon: section_params[:icon]"
    assert_includes sections, "icon: nil"
    assert_includes model, "Concerns::HasHeroicon"

    preview = File.read(
      File.expand_path(
        "../app/javascript/recording_studio_support/controllers/icon_preview_controller.js",
        __dir__
      )
    )
    frame = File.read(
      File.expand_path(
        "../app/views/recording_studio_support/shared/_icon_preview_frame.html.erb",
        __dir__
      )
    )
    helper = File.read(
      File.expand_path("../app/helpers/recording_studio_support/list_helper.rb", __dir__)
    )
    assert_includes preview, "previewUrl"
    assert_includes preview, "normalize"
    assert_includes preview, "#support_icon_preview"
    assert_includes preview, "frame.src"
    refute_includes preview, "flat-pack--icon"
    refute_includes preview, "nameValue"
    assert_includes frame, "turbo_frame_tag"
    assert_includes frame, "h-[calc(1.25rem+2*var(--form-control-padding)+2px)]"
    assert_includes frame, "support_icon_preview"
    assert_includes helper, "def support_icon_preview"
    assert_includes helper, "FlatPack::Shared::IconComponent"
    assert_includes helper, "Concerns::HasHeroicon.known_heroicon?"
    refute_includes helper, "def known_heroicon?"
    refute_includes helper, "heroicons.js"
  end

  def test_page_view_model_is_a_log_table
    source = File.read(File.expand_path("../app/models/recording_studio_support/page_view.rb", __dir__))

    assert_includes source, 'self.table_name = "recording_studio_support_page_views"'
    assert_includes source, "Deprecated in 0.25.0"
    assert_includes source, "def self.record!"
    refute_includes source, "recording_studio_recordable"

    pages_controller = File.read(
      File.expand_path("../app/controllers/recording_studio_support/pages_controller.rb", __dir__)
    )
    public_pages = File.read(
      File.expand_path("../app/controllers/recording_studio_support/public_pages_controller.rb", __dir__)
    )
    refute_includes pages_controller, "PageView.record!"
    refute_includes public_pages, "PageView.record!"
  end
end
