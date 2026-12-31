require "test_helper"

class CategoriesTest < ActionDispatch::IntegrationTest
  test "top page lists every group and category" do
    get root_path
    assert_response :success
    Category.groups.each_key { |group| assert_select "h2", group }
    assert_select "li", text: /Systems and Control/
  end

  test "category page with a dotted code renders" do
    get category_path(Category.find("eess.SY"))
    assert_response :success
    assert_select "h1", "Systems and Control"
  end

  test "unknown category is 404" do
    get "/categories/xx.YY"
    assert_response :not_found
  end
end

class CategoryTest < ActiveSupport::TestCase
  test "codes are unique" do
    codes = Category.all.map(&:code)
    assert_equal codes.uniq, codes
  end
end
