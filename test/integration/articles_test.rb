require "test_helper"

class ArticlesTest < ActionDispatch::IntegrationTest
  test "index lists published articles" do
    get root_path
    assert_response :success
    assert_select ".article-list__item h2 a", minimum: 1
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
