module ArticlesHelper
  ARTICLE_TAGS = Rails::HTML5::SafeListSanitizer.allowed_tags.to_a + %w[table thead tbody tr th td figure figcaption]
  ARTICLE_ATTRIBUTES = Rails::HTML5::SafeListSanitizer.allowed_attributes.to_a + %w[id style colspan rowspan]

  def article_body(article)
    sanitize article.html, tags: ARTICLE_TAGS, attributes: ARTICLE_ATTRIBUTES
  end
end
