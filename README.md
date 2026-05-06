# claudecode-article-samples

Claude Code プラグインのサンプル置き場。
[Zenn](https://zenn.dev/yukika) の記事用にプラグインを公開している。

## 想定読者

記事を読みながら手元で動かす人向け。本番運用は想定していない。

## 含まれるプラグイン

- **git-helper**: git-commit 支援(Conventional Commits メッセージ案 + 機密ファイルブロック)
  - 関連記事: https://zenn.dev/yukika/articles/20260506_claudecode_team_distribution_1_plugin

## インストール

このリポジトリは GitHub 上で公開されている前提で、Claude Code から直接 marketplace として追加できる。

```
/plugin marketplace add yukika8562/claudecode-article-samples
/plugin install git-helper@claudecode-article-samples
```

## 注意

- 学習用サンプル。自己責任で利用してください
- Issue / PR は基本対応しません
- 本番のチーム配布用途には適しません
