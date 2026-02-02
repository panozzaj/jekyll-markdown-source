# frozen_string_literal: true

require_relative "lib/jekyll-markdown-source/version"

Gem::Specification.new do |spec|
  spec.name = "jekyll-markdown-source"
  spec.version = JekyllMarkdownSource::VERSION
  spec.authors = ["Anthony Panozzo"]
  spec.email = ["panozzaj@gmail.com"]

  spec.summary = "Serve raw markdown source files for LLM/agent consumption"
  spec.description = <<~DESC
    Generates .md versions of Jekyll posts at the same URL path, allowing LLMs
    and AI agents to fetch clean markdown instead of HTML. Reduces token usage
    and improves content extraction accuracy.
  DESC
  spec.homepage = "https://github.com/panozzaj/jekyll-markdown-source"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 2.7.0"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["changelog_uri"] = "#{spec.homepage}/blob/main/CHANGELOG.md"

  spec.files = Dir.chdir(__dir__) do
    `git ls-files -z`.split("\x0").reject do |f|
      (File.expand_path(f) == __FILE__) ||
        f.start_with?(*%w[bin/ test/ spec/ features/ .git .github appveyor Gemfile])
    end
  end
  spec.require_paths = ["lib"]

  spec.add_dependency "jekyll", ">= 3.7", "< 5.0"
end
