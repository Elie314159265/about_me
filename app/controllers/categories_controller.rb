class CategoriesController < ApplicationController
  def index
    @groups = Category.groups
  end

  def show
    @category = Category.find(params[:id])
  end
end
