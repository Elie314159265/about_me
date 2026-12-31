# Overview

Rails で作った技術ブログ。静的 HTML に書き出して GitHub Pages で公開する。

## Categories

`config/categories.yml` に分野（Mathematics, Computer Science,
Electrical Engineering and Systems Science）と、その下の分類（例: `eess.SY` Systems and Control）を定義している。
扱う分野だけを載せているので、分類を増やすときはここにコードと名前を足す。
記事はどれか 1 つの分類コードを `category` に書く。トップページは分野ごとの分類一覧で、記事のある分類がリンクになる。

## Write Article

`content/articles/<slug>.md` を作る。URL は `/articles/<slug>/` になる。

```markdown
---
title: 記事タイトル
date: 2027-01-01
description: 一覧に出す概要（任意）
category: eess.SY   # 分類コード（config/categories.yml）
draft: true   # 任意。true の間は開発環境でだけ表示され、公開されない
---

本文（GitHub Flavored Markdown）。数式は $$x^2$$（インライン）や、前後に空行を入れた $$ ... $$（ブロック）で書ける。
```

## How to write article using LaTex (including PDF file)

`content/papers/<slug>/` に LaTeX 一式を置く。Markdown の記事と同じ分類の一覧に [pdf] 付きで並ぶ。
URL は `/papers/<slug>/`、PDF は `/papers/<slug>.pdf` になる。

```
content/papers/<slug>/
  paper.yml       # title, date, authors, category, draft（abstract は省略すると main.tex から取る）
  main.tex        # LuaLaTeX（ltjsarticle）で latexmk がコンパイルする
  references.bib
  latexmkrc       # 任意。置くとエンジンなどの設定を上書きできる（例: upLaTeX にしたいとき）
```

```sh
bin/rails papers:build   # public/papers/<slug>.pdf を作る（開発環境では下書きも）
```

`paper.yml` の `draft: true` を `false` にすると公開される。

## Confirm pages and pdf on your computer

```sh
bin/rails server   # http://localhost:3000 （下書きも表示される）
```

## Build static pages

LaTeX の記事の PDF もこのときにビルドされる（LaTeX が必要）。

```sh
RAILS_ENV=production SECRET_KEY_BASE_DUMMY=1 RAILS_RELATIVE_URL_ROOT=/about_me \
  bin/rails assets:precompile static:build   # _site/ に出力
```

## Publish

`main` に マージすると `.github/workflows/pages.yml` がビルドして GitHub Pages にデプロイする。
リポジトリの Settings → Pages → Source は「GitHub Actions」にしておくこと。
