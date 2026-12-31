// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "controllers"

// 記事本文の数式とコードを描画する（Turbo のページ遷移ごとに実行）
document.addEventListener("turbo:load", () => {
  const body = document.querySelector(".article__body")
  if (!body) return

  window.renderMathInElement?.(body, {
    delimiters: [
      { left: "\\[", right: "\\]", display: true },
      { left: "\\(", right: "\\)", display: false },
    ],
    throwOnError: false,
  })
  body.querySelectorAll("pre code").forEach((el) => window.hljs?.highlightElement(el))
})
