# frozen_string_literal: true

module RecordingStudioSupport
  module Api
    module ResponseSchemas
      module_function

      def collection(resource, type_name, item, query:)
        meta = meta_schema(query)
        object_schema(
          collection_properties(resource, type_name, item, meta),
          collection_example(resource, type_name, item, meta),
          required: COLLECTION_REQUIRED
        )
      end
      private_class_method :collection

      def recording(type_name, extra, required:)
        properties = base_recording_properties
        properties[:type] = string_field("Recordable type.", example: type_name)
        object_schema(properties.merge(extra), recording_example(type_name, extra), required: required)
      end
      private_class_method :recording

      def json_response(description, schema, status)
        { status => { description: description, content: { "application/json" => { schema: schema } } } }
      end
      private_class_method :json_response

      def response_description(openapi)
        openapi[:description].presence || openapi[:summary].presence || "Response."
      end
      private_class_method :response_description

      def status_for(operation)
        operation.to_sym == :create ? "201" : "200"
      end
      private_class_method :status_for

      def object_schema(properties, example, required:)
        { type: "object", properties: properties, required: required, additionalProperties: true, example: example }
      end
      private_class_method :object_schema

      def collection_properties(resource, type_name, item, meta)
        {
          resource: string_field("Collection name.", example: resource),
          type: string_field("Recordable name without the module.", example: type_name),
          records: { type: "array", items: item },
          meta: meta
        }
      end
      private_class_method :collection_properties

      def collection_example(resource, type_name, item, meta)
        { resource: resource, type: type_name, records: [item[:example]], meta: meta[:example] }
      end
      private_class_method :collection_example

      def meta_schema(query)
        object_schema(meta_properties(query), meta_example(query), required: META_REQUIRED)
      end
      private_class_method :meta_schema

      def meta_properties(query)
        properties = paging_properties.merge(total_count_property)
        properties[:q] = string_field("Search text, when q was sent.", example: query) if query
        properties
      end
      private_class_method :meta_properties

      def paging_properties
        {
          limit: { type: "integer", minimum: 1, example: 50, description: "Page size." },
          sort: string_field("Sort column.", example: "created_at"),
          order: { type: "string", enum: %w[asc desc], example: "desc", description: "Sort direction." },
          has_more: { type: "boolean", example: false, description: "Whether another page exists." },
          next_pagination_token: pagination_token_field
        }
      end
      private_class_method :paging_properties

      def pagination_token_field
        string_field(
          "Pass as pagination_token on the next request. Null when this is the last page.",
          example: nil, nullable: true
        )
      end
      private_class_method :pagination_token_field

      def total_count_property
        {
          total_count: {
            type: "integer", minimum: 0, example: 1,
            description: "Present when include_total is true."
          }
        }
      end
      private_class_method :total_count_property

      def meta_example(query)
        example = {
          limit: 50, sort: "created_at", order: "desc", has_more: false, next_pagination_token: nil
        }
        example[:q] = query if query
        example
      end
      private_class_method :meta_example
    end
  end
end
