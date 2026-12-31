class HomeController < ApplicationController
  def show
    @papers = Paper.all
    @articles = Article.all
  end
end
