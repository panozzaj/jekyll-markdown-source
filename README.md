# Jekyll Markdown Source

Generates `.md` versions of Jekyll posts for LLM and AI agent consumption.

Instead of parsing HTML with navigation, ads, and styling, LLMs can fetch clean markdown directly—reducing token usage and improving accuracy.

## How It Works

For each post at `/blog/2024/05/15/my-post/`, the plugin generates `/blog/2024/05/15/my-post.md` containing the raw markdown source with Liquid tags rendered.

## Installation

Add to your `Gemfile`:

```ruby
gem "jekyll-markdown-source"
```

Then add to your `_config.yml`:

```yaml
plugins:
  - jekyll-markdown-source
```

## Configuration

```yaml
markdown_source:
  include_frontmatter: false  # default: false
```

| Option | Default | Description |
|--------|---------|-------------|
| `include_frontmatter` | `false` | Include YAML frontmatter in output |

## Usage

After building your site, `.md` files will be available alongside your posts:

```
# HTML version
https://example.com/blog/2024/05/15/my-post/

# Markdown version
https://example.com/blog/2024/05/15/my-post.md
```

LLMs and agents can append `.md` to any post URL to get the markdown source.

## Server Configuration

### Content Negotiation with Accept Header

For seamless content negotiation, you can configure your server to redirect requests with `Accept: text/markdown` to the `.md` version automatically.

#### CloudFront Functions

If you're hosting on S3 + CloudFront, create a CloudFront Function for viewer requests:

```javascript
function handler(event) {
  var request = event.request;
  var uri = request.uri;
  var accept = request.headers['accept'] ? request.headers['accept'].value : '';

  // If requesting markdown and it's a blog post path (not already .md)
  if (accept.indexOf('text/markdown') !== -1 &&
      uri.match(/^\/blog\/\d{4}\/\d{1,2}\/\d{1,2}\/[^/]+\/?$/) &&
      !uri.match(/\.md$/)) {
    return {
      statusCode: 307,
      statusDescription: 'Temporary Redirect',
      headers: {
        'location': { value: uri.replace(/\/?$/, '.md') },
        'vary': { value: 'Accept' }
      }
    };
  }

  return request;
}
```

To deploy via AWS CLI:

```bash
# Create the function
aws cloudfront create-function \
  --name markdown-accept-redirect \
  --function-config '{"Comment":"Redirect Accept: text/markdown to .md files","Runtime":"cloudfront-js-2.0"}' \
  --function-code fileb://function.js

# Publish it
aws cloudfront publish-function \
  --name markdown-accept-redirect \
  --if-match <ETAG_FROM_CREATE>

# Associate with your distribution's default cache behavior
# (Update your distribution config to add FunctionAssociations)
```

#### Nginx

```nginx
location ~ ^/blog/\d{4}/\d{1,2}/\d{1,2}/[^/]+/?$ {
  if ($http_accept ~* "text/markdown") {
    rewrite ^(.*)/?$ $1.md redirect;
  }
}
```

#### Apache

```apache
RewriteEngine On
RewriteCond %{HTTP_ACCEPT} text/markdown
RewriteRule ^(blog/\d{4}/\d{1,2}/\d{1,2}/[^/]+)/?$ $1.md [R=307,L]
```

#### Caddy

```caddy
@markdown_request {
  header Accept *text/markdown*
  path_regexp post ^/blog/\d{4}/\d{1,2}/\d{1,2}/[^/]+/?$
}
redir @markdown_request {path}.md 307
```

## Why Markdown for LLMs?

- **Fewer tokens**: Markdown is 2-5x smaller than equivalent HTML
- **Cleaner content**: No navigation, scripts, or styling to filter out
- **Better extraction**: LLMs understand markdown natively
- **Faster responses**: Less content to process

## Background

This plugin was inspired by the [llms.txt proposal](https://llmstxt.org/) and [this article on supporting markdown search for LLMs](https://build.ms/2026/2/2/supporting-markdown-search-for-llms/).

## License

MIT License. See [LICENSE](LICENSE) for details.
