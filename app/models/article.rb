# Markdown files in content/articles/ are the articles.
#
# Each file starts with YAML front matter:
#
#   ---
#   title: 記事タイトル
#   date: 2027-01-01
#   description: 概要（任意）
#   category: eess.SY   # config/categories.yml の分類コード
#   draft: true   # 任意。true の記事は公開ビルドに含めない
#   ---
#
# The file name (without .md) becomes the URL slug: /articles/<slug>/
class Article
  DIRECTORY = Rails.root.join("content/articles")
  FRONT_MATTER = /\A---\s*\n(.*?)\n---\s*\n/m

  attr_reader :slug, :title, :date, :description, :category, :body

  class << self
    def all(include_drafts: Rails.env.development?)
      articles = Dir[DIRECTORY.join("*.md")].map { |path| from_file(path) }
      articles.reject!(&:draft?) unless include_drafts
      articles.sort_by { |article| [ article.date, article.slug ] }.reverse
    end

    def find(slug)
      all.find { |article| article.slug == slug } or
        raise ActiveRecord::RecordNotFound, "Article not found: #{slug}"
    end

    def from_file(path)
      source = File.read(path)
      match = FRONT_MATTER.match(source) or raise ArgumentError, "#{path}: front matter is missing"
      meta = YAML.safe_load(match[1], permitted_classes: [ Date ]) || {}
      new(slug: File.basename(path, ".md"), body: match.post_match, **meta.symbolize_keys)
    end
  end

  def initialize(slug:, title:, date:, category:, body:, description: nil, draft: false)
    @slug = slug
    @title = title
    @date = date.is_a?(Date) ? date : Date.parse(date.to_s)
    @description = description
    @category = Category.find(category)
    @draft = draft
    @body = body
  end

  def draft? = @draft

  def to_param = slug

  def to_partial_path = "articles/article"

  def html
    Kramdown::Document.new(body, input: "GFM", hard_wrap: false, syntax_highlighter: nil, math_engine: :mathjax).to_html
  end
end
