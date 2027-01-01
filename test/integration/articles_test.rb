require "test_helper"

class ArticlesTest < ActionDispatch::IntegrationTest
  test "published articles are listed in their category" do
    Article.all(include_drafts: false).each do |article|
      get category_path(article.category)
      assert_response :success
      assert_select "a[href=?]", article_path(article)
    end
  end

  test "every published article renders" do
    Article.all(include_drafts: false).each do |article|
      get article_path(article)
      assert_response :success
      assert_select "h1", article.title
    end
  end

  test "unknown article is 404" do
    get article_path("no-such-article")
    assert_response :not_found
  end
end
