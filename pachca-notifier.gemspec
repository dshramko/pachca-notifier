# frozen_string_literal: true

require_relative "lib/pachca/notifier/version"

Gem::Specification.new do |spec|
  spec.name    = "pachca-notifier"
  spec.version = Pachca::Notifier::VERSION
  spec.authors = ["Dmitry Shramko"]
  spec.email   = ["da.shramko@gmail.com"]

  spec.summary     = "A simple wrapper for posting messages to Pachca incoming webhooks"
  spec.description = "Send messages to the Pachca corporate messenger via incoming webhooks. " \
                     "Zero runtime dependencies, only the Ruby standard library."
  spec.homepage    = "https://github.com/dshramko/pachca-notifier"
  spec.license     = "MIT"

  spec.required_ruby_version = ">= 2.7"

  spec.metadata["source_code_uri"]   = spec.homepage
  spec.metadata["documentation_uri"] = "https://dev.pachca.com/guides/incoming-webhooks"

  spec.files = Dir["lib/**/*.rb"] + %w[README.md LICENSE.txt]
  spec.require_paths = ["lib"]

  spec.add_development_dependency "rake", "~> 13.0"
  spec.add_development_dependency "rspec", "~> 3.13"
end
