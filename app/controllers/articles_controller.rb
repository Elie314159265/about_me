class ArticlesController < ApplicationController
  # Markdown articles and LaTeX papers are listed together as 記事.
  def index
    @entries = (Article.all + Paper.all).sort_by { |entry| [ entry.date, entry.slug ] }.reverse
  end

  def show
    @article = Article.find(params[:id])
  end
end
