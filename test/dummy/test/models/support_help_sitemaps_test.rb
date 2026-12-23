# frozen_string_literal: true

require "test_helper"

class SupportHelpSitemapsTest < ActiveSupport::TestCase
  setup do
    load Rails.root.join("db/seeds.rb")
    @user = User.find_by!(email: "admin@admin.com")
    Current.actor = @user
    install_fake_sitemaps!
    RecordingStudioSupport::Sitemaps.register!
  end

  teardown do
    Current.actor = nil
    uninstall_fake_sitemaps!
  end

  test "support help source emits help and kept sections with published articles" do
    entries = sitemap_entries
    locs = entries.map(&:loc)

    assert_includes locs, "https://www.example.test/help"
    assert_includes locs, "https://www.example.test/help/sections/getting-started"
    assert_includes locs, "https://www.example.test/help/sections/billing"
    assert_includes locs, "https://www.example.test/help/sections/developers"

    help = entries.find { |entry| entry.loc == "https://www.example.test/help" }
    billing = entries.find { |entry| entry.loc.end_with?("/help/sections/billing") }

    assert_equal "Help", help.type
    assert_equal "Hi, how can we help?", help.title
    assert help.lastmod.present?
    assert_equal "Help section", billing.type
    assert_equal "Billing", billing.title
    assert_equal seeded_section("Billing"), billing.recording
    assert billing.lastmod.present?
  end

  test "support help source skips empty and trashed sections" do
    token = SecureRandom.hex(4)
    empty = RecordingStudioSupport::Sections.create!(
      root_recording: seeded_section("Billing").parent_recording,
      title: "Empty answers #{token}",
      actor: @user
    )
    RecordingStudioSupport::Sections.trash!(
      recording: seeded_section("Developers"),
      actor: @user
    )

    locs = sitemap_entries.map(&:loc)

    refute_includes locs, "https://www.example.test/help/sections/#{empty.recordable.slug}"
    refute_includes locs, "https://www.example.test/help/sections/developers"
    assert_includes locs, "https://www.example.test/help/sections/billing"
  end

  test "support help source uses the host help routes" do
    helpers = Object.new
    helpers.define_singleton_method(:public_help_path) { "/answers" }
    helpers.define_singleton_method(:public_help_section_path) { |slug| "/answers/sections/#{slug}" }

    RecordingStudioSupport::Sitemaps.stub(:url_helpers, helpers) do
      locs = sitemap_entries.map(&:loc)

      assert_includes locs, "https://www.example.test/answers"
      assert_includes locs, "https://www.example.test/answers/sections/billing"
      refute_includes locs, "https://www.example.test/help"
    end
  end

  test "support help source falls back to the configured public path" do
    helpers = Object.new
    previous_path = RecordingStudioSupport.configuration.public_pages_path
    RecordingStudioSupport.configuration.public_pages_path = "/answers"

    RecordingStudioSupport::Sitemaps.stub(:url_helpers, helpers) do
      locs = sitemap_entries.map(&:loc)

      assert_includes locs, "https://www.example.test/answers"
      assert_includes locs, "https://www.example.test/answers/sections/billing"
    end
  ensure
    RecordingStudioSupport.configuration.public_pages_path = previous_path
  end

  test "support help source skips entries when AbsoluteUrl returns nil" do
    RecordingStudioSitemaps::AbsoluteUrl.define_singleton_method(:call) { |_path| nil }

    assert_empty sitemap_entries
  end

  test "register stays quiet when sitemaps is not loaded" do
    uninstall_fake_sitemaps!

    refute defined?(RecordingStudioSitemaps)
    assert_nil RecordingStudioSupport::Sitemaps.register!
  end

  private

  def sitemap_entries
    batch = []
    RecordingStudioSitemaps.sources.fetch(:support_help).call(batch)
    batch
  end

  def install_fake_sitemaps!
    return if defined?(RecordingStudioSitemaps)

    sitemaps = Module.new
    sitemaps.const_set(
      :Entry,
      Struct.new(:loc, :lastmod, :changefreq, :priority, :title, :type, :recording, keyword_init: true)
    )
    absolute_url = Module.new
    absolute_url.define_singleton_method(:call) do |path|
      value = path.to_s.strip
      next if value.blank?
      next value if value.start_with?("http://", "https://")
      next unless value.start_with?("/")

      "https://www.example.test#{value}"
    end
    sitemaps.const_set(:AbsoluteUrl, absolute_url)
    sources = {}
    sitemaps.define_singleton_method(:sources) { sources }
    sitemaps.define_singleton_method(:register_source) do |name, &block|
      sources[name] = block
    end
    Object.const_set(:RecordingStudioSitemaps, sitemaps)
    @installed_fake_sitemaps = true
  end

  def uninstall_fake_sitemaps!
    return unless @installed_fake_sitemaps

    Object.send(:remove_const, :RecordingStudioSitemaps) if defined?(RecordingStudioSitemaps)
    @installed_fake_sitemaps = false
  end
end
