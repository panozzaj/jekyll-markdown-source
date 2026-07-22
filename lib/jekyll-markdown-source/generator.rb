# frozen_string_literal: true

module JekyllMarkdownSource
  # Prevent the .md files from being cleaned by Jekyll
  class MarkdownSourceFile < Jekyll::StaticFile
    def write(dest)
      true # File is written by the generator, just prevent cleanup
    end
  end

  class Generator < Jekyll::Generator
    safe true
    priority :lowest # Run after other generators

    def generate(site)
      config = site.config["markdown_source"] || {}
      include_frontmatter = config["include_frontmatter"] || false

      # Ensure destination exists
      FileUtils.mkdir_p(site.dest) unless File.directory?(site.dest)

      site.posts.docs.each do |post|
        content = render_content(site, post, include_frontmatter)

        # Get the URL path without trailing slash
        # e.g., /blog/2024/05/15/post-title/ -> /blog/2024/05/15/post-title
        url_base = post.url.chomp("/")
        dir = File.dirname(url_base)
        filename = "#{File.basename(url_base)}.md"

        # Create directory structure
        dest_dir = File.join(site.dest, dir)
        FileUtils.mkdir_p(dest_dir)

        # Write the markdown file
        dest_path = File.join(dest_dir, filename)
        File.write(dest_path, content)

        # Register as static file to prevent cleanup
        site.static_files << MarkdownSourceFile.new(site, site.dest, dir, filename)
      end
    end

    private

    def render_content(site, post, include_frontmatter)
      # Read raw content
      raw_content = File.read(post.path)

      # Split frontmatter from content
      if raw_content =~ /\A---\s*\n(.*?\n?)^---\s*$\n?(.*)/m
        frontmatter_str = $1
        body = $2
      else
        frontmatter_str = ""
        body = raw_content
      end

      # Render Liquid tags in the body
      payload = site.site_payload.merge("page" => post.data)
      info = { registers: { site: site, page: post.to_liquid } }
      rendered_body = site.liquid_renderer.file(post.path).parse(body).render!(payload, info)

      if include_frontmatter
        "---\n#{frontmatter_str}---\n\n#{rendered_body}"
      else
        rendered_body.lstrip
      end
    end
  end
end
