# frozen_string_literal: true

require "test_helper"

class ResponseSchemasTest < Minitest::Test
  Schemas = RecordingStudioSupport::Api::ResponseSchemas
  Search = RecordingStudioSupport::Api::Search
  Page = RecordingStudioSupport::Api::PAGE_TYPE

  def test_without_api_the_registration_omits_responses
    refute defined?(RecordingStudioApi::Lookup)
    refute Schemas.response_docs_supported?
    refute Search.openapi.key?(:responses)

    page = Schemas.schema_for(Page, :show)
    assert page.dig(:properties, :title)
    assert_equal "How do I get a receipt?", page.dig(:example, :title)
    refute page[:properties].key?(:status)
    refute page[:properties].key?(:draft)

    operations_page = Schemas.schema_for(Page, :show, api: :operations)
    assert_equal "published", operations_page.dig(:example, :status)
    assert operations_page[:properties].key?(:seo_title)
    assert operations_page[:properties].key?(:public_url)
    refute operations_page[:properties].key?(:just_published)
  end

  def test_explicit_schema_reader_adds_responses_without_documented_schema
    with_api(lookup_class, schema_reader) do
      assert Schemas.response_docs_supported?

      schema = Search.openapi.dig(:responses, "200", :content, "application/json", :schema)
      record = schema.dig(:properties, :records, :items, :properties)
      assert record[:title]
      refute record.key?(:draft)
      refute record.key?(:status)
    end
  end

  def test_lookup_without_a_schema_reader_omits_responses
    with_api(lookup_class) do
      refute Schemas.response_docs_supported?
      refute Search.openapi.key?(:responses)
    end
  end

  def test_documented_schema_adds_responses
    with_api(lookup_with_documented_schema) do
      assert Schemas.response_docs_supported?
      assert Search.openapi.dig(:responses, "200", :content, "application/json", :schema, :properties)
    end
  end

  def test_api_1_31_is_the_dev_floor_and_the_explicit_schema_reader_stays
    requirement = Gem::Requirement.new(">= 1.31.0", "< 2.0")

    assert requirement.satisfied_by?(Gem::Version.new("1.31.0"))
    refute requirement.satisfied_by?(Gem::Version.new("1.30.0"))
    refute requirement.satisfied_by?(Gem::Version.new("2.0.0"))

    [File.expand_path("../Gemfile", __dir__), File.expand_path("dummy/Gemfile", __dir__)].each do |path|
      assert_includes File.read(path), 'gem "recording_studio_api", ">= 1.31.0", "< 2.0"'
    end

    reference = File.read(File.expand_path("../docs/api.md", __dir__))
    assert_includes reference, "API 1.27.0 and 1.28.0 publish a declared 200"
    assert_includes reference, "RecordResponseSchema.explicit_schema"
    assert_includes reference, "Support does not pass it."
  end

  def test_declared_schemas_list_handler_fields_when_docs_are_supported
    Schemas.stub(:response_docs_supported?, true) do
      schema = Search.openapi.dig(:responses, "200", :content, "application/json", :schema)
      record = schema.dig(:properties, :records, :items, :properties)

      assert record[:title]
      assert record[:description]
      assert record[:icon]
      assert record[:body]
      refute record.key?(:status)
      refute record.key?(:draft)
      assert_equal "How do I get a receipt?", schema.dig(:example, :records, 0, :title)
      refute_equal({}, schema[:example])
    end
  end

  private

  def with_api(lookup, reader = nil)
    raise "RecordingStudioApi is already loaded" if defined?(RecordingStudioApi)

    api = Module.new
    api.const_set(:Lookup, lookup)
    api.const_set(:RecordResponseSchema, reader) if reader
    Object.const_set(:RecordingStudioApi, api)
    yield
  ensure
    Object.send(:remove_const, :RecordingStudioApi) if defined?(RecordingStudioApi)
  end

  def lookup_class
    Class.new
  end

  def schema_reader
    Module.new do
      def self.explicit_schema(*)
        { type: "object" }
      end
    end
  end

  def lookup_with_documented_schema
    Class.new do
      def documented_schema
        nil
      end
      private :documented_schema
    end
  end
end
