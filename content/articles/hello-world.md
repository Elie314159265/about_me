---
title: ブログを始めました
date: 2027-01-01
description: このサイトの仕組みと、記事の書き方のメモ。
tags: [rails, github-pages]
---

このサイトは Rails で作り、静的 HTML に書き出して GitHub Pages で公開しています。

## 記事の書き方

`content/articles/` に Markdown ファイルを置くと記事になります。ファイル名がそのまま URL になります。

```ruby
class Article
  def to_param = slug
end
```

## 数式

インライン数式は $$e^{i\pi} + 1 = 0$$ のように書けます。

ブロック数式は前後に空行を入れて書きます。

$$
\dot{x} = f(x) + g(x)u, \quad V(x) = \frac{1}{2}x^\top P x
$$
