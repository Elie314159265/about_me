# Satoru Yabushita Dev

Rails で作った技術ブログ。静的 HTML に書き出して GitHub Pages で公開する。

## 記事を書く

`content/articles/<slug>.md` を作る。URL は `/articles/<slug>/` になる。

```markdown
---
title: 記事タイトル
date: 2027-01-01
description: 一覧に出す概要（任意）
tags: [rails, control]
draft: true   # 任意。true の間は開発環境でだけ表示され、公開されない
---

本文（GitHub Flavored Markdown）。数式は $$x^2$$（インライン）や、前後に空行を入れた $$ ... $$（ブロック）で書ける。
```

## ローカルで確認

```sh
bin/rails server   # http://localhost:3000 （下書きも表示される）
```

## 静的サイトのビルド

```sh
RAILS_ENV=production SECRET_KEY_BASE_DUMMY=1 RAILS_RELATIVE_URL_ROOT=/about_me \
  bin/rails assets:precompile static:build   # _site/ に出力
```

## 公開

`main` に push すると `.github/workflows/pages.yml` がビルドして GitHub Pages にデプロイする。
リポジトリの Settings → Pages → Source は「GitHub Actions」にしておくこと。
