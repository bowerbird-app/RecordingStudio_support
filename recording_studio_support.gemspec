# frozen_string_literal: true

require_relative "lib/recording_studio_support/version"

Gem::Specification.new do |spec|
  spec.name        = "recording_studio_support"
  spec.version     = RecordingStudioSupport::VERSION
  spec.authors     = ["Bowerbird"]
  spec.homepage    = "https://github.com/bowerbird-app/RecordingStudio_support"
  spec.summary     = "Self-serve support pages and signed-in tickets for Recording Studio hosts"
  spec.description = "The support team writes help pages under a SupportCenter. People help themselves at /help. " \
                     "Signed-in users and the support team talk on tagged ticket threads under the support mount."
  spec.license     = "MIT"
  spec.required_ruby_version = ">= 3.3.0"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["changelog_uri"] = "#{spec.homepage}/blob/main/CHANGELOG.md"
  spec.metadata["rubygems_mfa_required"] = "true"

  spec.files = Dir.chdir(File.expand_path(__dir__)) do
    Dir["{app,config,db,lib}/**/*", "MIT-LICENSE", "Rakefile", "README.md"]
  end

  spec.add_dependency "flat_pack", ">= 0.2.0", "< 1.0"
  spec.add_dependency "rails", "~> 8.1.0"
  spec.add_dependency "recording_studio", ">= 7.15.0", "< 8.0"
  spec.add_dependency "recording_studio_accessible", ">= 0.44.0", "< 2.0"
  spec.add_dependency "recording_studio_admin", ">= 2.16.0", "< 3.0"
  spec.add_dependency "recording_studio_api", ">= 1.31.0", "< 2.0"
  spec.add_dependency "recording_studio_attachable", ">= 0.28.0", "< 2.0"
  spec.add_dependency "recording_studio_messages", ">= 0.49.0", "< 2.0"
  spec.add_dependency "recording_studio_metrics", ">= 0.9.0", "< 2.0"
  spec.add_dependency "recording_studio_moveable", ">= 5.0.0", "< 7.0"
  spec.add_dependency "recording_studio_notifications", ">= 0.25.0", "< 2.0"
  spec.add_dependency "recording_studio_notifications_email", ">= 0.5.4", "< 2.0"
  spec.add_dependency "recording_studio_orderable", ">= 0.10.0", "< 2.0"
  spec.add_dependency "recording_studio_publishable", ">= 1.15.0", "< 2.0"
  spec.add_dependency "recording_studio_search", ">= 0.14.0", "< 2.0"
  spec.add_dependency "recording_studio_trashable", ">= 0.17.0", "< 2.0"
  spec.add_dependency "recording_studio_views", ">= 0.14.0", "< 2.0"
  spec.add_dependency "view_component", ">= 4.14", "< 5"
end
