require "test_helper"

class PapersTest < ActionDispatch::IntegrationTest
  test "published papers are listed in their category" do
    Paper.all(include_drafts: false).each do |paper|
      get category_path(paper.category)
      assert_response :success
      assert_select "a[href=?]", paper_path(paper)
    end
  end

  test "every published paper renders" do
    Paper.all(include_drafts: false).each do |paper|
      get paper_path(paper)
      assert_response :success
      assert_select "h1", paper.title
    end
  end

  test "draft papers are not published" do
    Paper.all(include_drafts: true).select(&:draft?).each do |paper|
      get paper_path(paper)
      assert_response :not_found
    end
  end
end

class PaperTest < ActiveSupport::TestCase
  test "abstract comes from the abstract environment without comments" do
    paper = Paper.all(include_drafts: true).find { |p| p.slug == "adaptive-backstepping-schemes" }
    assert_match "strict-feedback", paper.abstract
    assert_no_match "%", paper.abstract
  end
end

class LayoutTest < ActionDispatch::IntegrationTest
  # Static hosts may not send a charset header, so the HTML must declare it.
  test "pages declare UTF-8 in the HTML" do
    get root_path
    assert_select "head > meta[charset=utf-8]:first-child"
  end
end
