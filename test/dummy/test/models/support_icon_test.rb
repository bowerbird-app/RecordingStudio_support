# frozen_string_literal: true

require "test_helper"

class SupportIconTest < ActiveSupport::TestCase
  test "section and page reject an unknown icon and allow a blank one" do
    section = RecordingStudioSupport::SupportSection.new(title: "Icons", icon: "book")
    page = RecordingStudioSupport::SupportPage.new(title: "Icons", icon: "book")

    refute_predicate section, :valid?
    refute_predicate page, :valid?
    assert_includes section.errors[:icon], "\"book\" is not a known FlatPack icon"
    assert_includes page.errors[:icon], "\"book\" is not a known FlatPack icon"
    assert(section.errors.details[:icon].any? { |entry| entry[:error] == :inclusion })
    assert(page.errors.details[:icon].any? { |entry| entry[:error] == :inclusion })

    I18n.with_locale(:fr) do
      french = RecordingStudioSupport::SupportSection.new(title: "Icônes", icon: "book")

      refute_predicate french, :valid?
      assert_includes french.errors[:icon], "« book » n’est pas une icône FlatPack connue"
    end

    section.icon = ""
    page.icon = nil
    assert_predicate section, :valid?
    assert_predicate page, :valid?

    malformed = RecordingStudioSupport::SupportSection.new(title: "Icons", icon: "not a name!")
    refute_predicate malformed, :valid?
    assert_includes malformed.errors[:icon], "must be a Heroicons name like credit-card"
    assert(malformed.errors.details[:icon].any? { |entry| entry[:error] == :invalid })
  end

  test "section accepts a FlatPack heroicon and an alias FlatPack already maps" do
    section = RecordingStudioSupport::SupportSection.new(title: "Icons", icon: "book-open")
    aliased = RecordingStudioSupport::SupportSection.new(title: "Search", icon: "search")

    assert_predicate section, :valid?
    assert_predicate aliased, :valid?
    assert RecordingStudioSupport::Concerns::HasHeroicon.known_heroicon?("book-open")
    refute RecordingStudioSupport::Concerns::HasHeroicon.known_heroicon?("book")
  end
end
