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
end
