# frozen_string_literal: true

require "test_helper"

class SupportSectionIconTest < Minitest::Test
  def test_has_heroicon_concern_defines_icon_normalization
    source = File.read(
      File.expand_path("../app/models/recording_studio_support/concerns/has_heroicon.rb", __dir__)
    )

    assert_includes source, "ICON_FORMAT"
    assert_includes source, "normalize_icon"
    assert_includes source, 'tr("_", "-")'
    assert_includes source, "allow_blank: true"
    assert_includes source, 'Copy.t("errors.icon_format"'
    assert_includes source, "example:"
    assert_includes source, 'Copy.t("errors.icon_unknown"'
    assert_includes source, ":inclusion"
    assert_includes source, "name: icon"
    assert_includes source, "icon_is_known_flatpack_heroicon"
    assert_includes source, "def self.known_heroicon?"
    assert_includes source, "FlatPack::Heroicons.fetch"
    assert_includes source, "FlatPack::Shared::IconComponent::NAME_MAP"
    refute_includes source, "%w["
  end

  def test_support_section_and_page_include_has_heroicon
    section = File.read(
      File.expand_path("../app/models/recording_studio_support/support_section.rb", __dir__)
    )
    page = File.read(
      File.expand_path("../app/models/recording_studio_support/support_page.rb", __dir__)
    )

    assert_includes section, "Concerns::HasHeroicon"
    assert_includes page, "Concerns::HasHeroicon"
  end

  def test_public_help_index_renders_section_icon_row
    index = File.read(
      File.expand_path("../app/views/recording_studio_support/public_pages/_results.html.erb", __dir__)
    )

    assert_includes index, "support_section_icon_name"
    assert_includes index, "support_section_icon"
    assert_includes index, "flex items-start gap-3"
    assert_includes index, "support_article_count_label"
  end
end
