# frozen_string_literal: true

module RecordingStudioSupport
  module McpCopy
    module ActionCopy
      PAGE_LEADS = {
        move:
          "Moves a support page to another SupportSection. Pass the page recording id and parent_id " \
          "as the destination section recording id from list_support_sections.",
        publish:
          "Publishes a support page so people can read it. Pass the page recording id. The page must " \
          "already exist. Create it first with create_support_page.",
        unpublish:
          "Unpublishes a support page. Pass the page recording id. The page must already exist.",
        destroy:
          "Removes a help page from the SupportCenter. That page is an article staff publish for " \
          "people to read. It moves to trash the same way staff delete it on the admin site, so " \
          "it is no longer live. Pass the page recording id."
      }.freeze
      PAGE_OUTPUTS = {
        move: "The support page after the move.",
        publish: "The support page after publish.",
        unpublish: "The support page after unpublish.",
        destroy: "Returns the help page after it is moved to trash."
      }.freeze
      SECTION_LEADS = {
        reorder:
          "Sets the order of help pages in a SupportSection. Pass the section recording id. " \
          "Send ordered_recording_ids as the page recording ids in the new order. " \
          "A partial list moves those pages to the front. Pages stay in this section.",
        move_position:
          "Moves one help page to a new place in its SupportSection. Pass the section recording id. " \
          "Send recording_id as the page to move and to_index as the zero-based place. " \
          "The page stays in this section."
      }.freeze
      SECTION_OUTPUTS = {
        reorder: "The support section after its pages are reordered.",
        move_position: "The support section after the page moves."
      }.freeze

      module_function

      def lead_for(type, verb)
        return SECTION_LEADS[verb.to_sym] if section_action?(type, verb)

        PAGE_LEADS[verb.to_sym]
      end

      def output_for(type, verb)
        return SECTION_OUTPUTS[verb.to_sym] if section_action?(type, verb)

        PAGE_OUTPUTS[verb.to_sym]
      end

      def section_action?(type, verb)
        type.to_s == Api::SECTION_TYPE && SECTION_LEADS.key?(verb.to_sym)
      end
    end
  end
end
