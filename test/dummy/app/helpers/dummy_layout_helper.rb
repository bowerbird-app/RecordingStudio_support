# frozen_string_literal: true

# Host layout helpers. Core's default layout is used as-is; this module is
# included on ActionView so the before hook can render the language selector.
module DummyLayoutHelper
  def dummy_language_selector
    return unless respond_to?(:recording_studio_language_selector)

    recording_studio_language_selector(
      class: [
        "dummy-language-selector flex shrink-0 items-center gap-1.5",
        "[&_label]:sr-only [&_button]:sr-only [&_.flat-pack-input-wrapper]:mb-0",
        "[&_.flat-pack-select]:min-h-8 [&_.flat-pack-select]:min-w-28",
        "[&_.flat-pack-select]:py-1 [&_.flat-pack-select]:text-sm"
      ].join(" "),
      data: {
        turbo: false,
        controller: "dummy-language-selector",
        action: "change->dummy-language-selector#submit"
      }
    )
  end
end
