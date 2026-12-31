// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "controllers"

const mathDelimiters = [
  { left: "\\[", right: "\\]", display: true },
  { left: "\\(", right: "\\)", display: false },
]

// LaTeX をそのまま書く論文の概要では $...$ と $$...$$ も数式にする
const latexDelimiters = [
  { left: "$$", right: "$$", display: true },
  { left: "$", right: "$", display: false },
  ...mathDelimiters,
]

// 数式とコードを描画する（Turbo のページ遷移ごとに実行）
document.addEventListener("turbo:load", () => {
  document.querySelectorAll(".article__body").forEach((body) => {
    window.renderMathInElement?.(body, { delimiters: mathDelimiters, throwOnError: false })
    body.querySelectorAll("pre code").forEach((el) => window.hljs?.highlightElement(el))
  })
  document.querySelectorAll(".math").forEach((el) => {
    window.renderMathInElement?.(el, { delimiters: latexDelimiters, throwOnError: false })
  })
})
