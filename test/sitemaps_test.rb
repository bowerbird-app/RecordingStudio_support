# frozen_string_literal: true

require "test_helper"

class SitemapsTest < Minitest::Test
  def test_register_is_a_noop_when_sitemaps_is_not_loaded
    refute defined?(RecordingStudioSitemaps)

    assert_nil RecordingStudioSupport::Sitemaps.register!
  end

  def test_engine_registers_the_help_source_after_prepare
    prepares = File.read(
      File.expand_path("../lib/recording_studio_support/engine/runtime_prepares.rb", __dir__)
    )
    gemspec = File.read(File.expand_path("../recording_studio_support.gemspec", __dir__))

    assert_includes prepares, 'initializer "recording_studio_support.sitemaps"'
    assert_includes prepares, "RecordingStudioSupport::Sitemaps.register!"
    refute_includes gemspec, "recording_studio_sitemaps"
  end

  def test_register_adds_the_support_help_source_when_sitemaps_is_defined
    sources = {}
    sitemaps = Module.new
    sitemaps.define_singleton_method(:register_source) do |name, &block|
      sources[name] = block
    end

    with_sitemaps(sitemaps) do
      RecordingStudioSupport::Sitemaps.register!
    end

    assert sources.key?(:support_help)
  end

  private

  def with_sitemaps(sitemaps)
    Object.const_set(:RecordingStudioSitemaps, sitemaps)
    yield
  ensure
    Object.send(:remove_const, :RecordingStudioSitemaps) if defined?(RecordingStudioSitemaps)
  end
end
