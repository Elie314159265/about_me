# A paper is an article written in LaTeX, a project in content/papers/<slug>/.
# It is listed with the Markdown articles as 記事.
#
#   content/papers/<slug>/
#     paper.yml        # metadata (below)
#     main.tex         # entry point, compiled with LuaLaTeX by latexmk
#     latexmkrc        # optional: overrides the default latexmk settings
#     ...              # .bib, figures, included .tex files
#
# paper.yml:
#
#   title: 記事タイトル
#   date: 2027-01-01
#   authors: [Satoru Yabushita]
#   abstract: 概要（省略すると main.tex の abstract 環境から取る）
#   category: eess.SY   # config/categories.yml の分類コード
#   draft: true   # true の間は公開ビルドに含めない
#
# `bin/rails papers:build` compiles each paper to public/papers/<slug>.pdf.
class Paper
  DIRECTORY = Rails.root.join("content/papers")
  PDF_DIRECTORY = Rails.public_path.join("papers")

  attr_reader :slug, :title, :date, :authors, :category

  class << self
    def all(include_drafts: Rails.env.development?)
      papers = Dir[DIRECTORY.join("*/paper.yml")].map { |path| from_directory(File.dirname(path)) }
      papers.reject!(&:draft?) unless include_drafts
      papers.sort_by { |paper| [ paper.date, paper.slug ] }.reverse
    end

    def find(slug)
      all.find { |paper| paper.slug == slug } or
        raise ActiveRecord::RecordNotFound, "Paper not found: #{slug}"
    end

    def from_directory(directory)
      meta = YAML.safe_load_file(File.join(directory, "paper.yml"), permitted_classes: [ Date ]) || {}
      new(slug: File.basename(directory), **meta.symbolize_keys)
    end
  end

  def initialize(slug:, title:, date:, category:, authors: [], abstract: nil, draft: false)
    @slug = slug
    @title = title
    @date = date.is_a?(Date) ? date : Date.parse(date.to_s)
    @authors = Array(authors)
    @abstract = abstract
    @category = Category.find(category)
    @draft = draft
  end

  def draft? = @draft

  def to_param = slug

  def to_partial_path = "papers/paper"

  def directory = DIRECTORY.join(slug)

  def source = directory.join("main.tex")

  def pdf_path = PDF_DIRECTORY.join("#{slug}.pdf")

  def pdf_filename = "#{slug}.pdf"

  def pdf_built? = pdf_path.exist?

  # Plain text with LaTeX math ($...$), rendered by KaTeX in the browser.
  def abstract
    @abstract.presence || abstract_from_source
  end

  private
    def abstract_from_source
      return unless source.exist?

      text = source.read[/\\begin\{abstract\}(.*?)\\end\{abstract\}/m, 1]
      return unless text

      text.gsub(/(?<!\\)%.*$/, "")                    # LaTeX comments
          .gsub(/(?<=[^\x00-\x7F])\s*\n\s*(?=[^\x00-\x7F])/, "") # line breaks inside Japanese text
          .squish
    end
end
