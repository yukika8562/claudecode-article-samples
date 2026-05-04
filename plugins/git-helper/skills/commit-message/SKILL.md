---
description: Conventional Commits 形式のコミットメッセージ案を作成し、ユーザー承認後にステージング・コミットする。type/scope 選定や件名・本文の長さチェック、コミット前の機密情報チェックを含む。
allowed-tools:
  - Bash(git status *)
  - Bash(git diff *)
  - Bash(git log *)
  - Bash(git add *)
  - Bash(git commit *)
---

# commit-message skill

未コミットの変更を読み、機密情報をチェックして問題なければ Conventional Commits 形式でコミットする。

## 手順

1. `git status` と `git diff` で未コミットの変更内容を確認する
   - 変更が無ければ何もせず終了する
2. **機密情報チェック**: 変更内容に下記のような機密情報らしき文字列が含まれていないか確認する
   - 検出した場合はコミット作業を中断し、ユーザーに該当箇所を報告して指示を仰ぐ
3. 変更内容から `type` を推定する(下記の最小ルール)
4. Conventional Commits 形式のメッセージ案を 1 通、ユーザーに提示する
   - このコミットに含める対象ファイルもあわせて提示する
5. ユーザーが承認したら、対象ファイルだけを `git add` でステージングする
   - 機密ファイル名(`.env` や `*.pem` など)が引数に含まれていると PreToolUse hook がブロックする
6. `git commit -m "<message>"` を実行する
7. push は行わない

## 機密情報チェック観点

`git diff` の中身に以下のような文字列が含まれていないか確認する。検出した場合は **コミットを中断** してユーザーに報告する。

- API キー / アクセストークン: `AKIA...`(AWS)、`sk-...`(OpenAI)、`ghp_...`(GitHub)、`xox[baprs]-...`(Slack)
- 認可ヘッダ: `Bearer <token>`、`Authorization: Basic ...`
- 鍵情報: `-----BEGIN ... PRIVATE KEY-----`、`private_key=...`
- パスワード/シークレット: `password=...`、`secret=...`、`db_password=...`
- 接続文字列: 平文パスワードを含む URL(`postgres://user:pass@...` など)

教材としての最小チェック観点。本番運用ではより網羅的な検査ツール(例: gitleaks, truffleHog)と併用する。

## type 推定ルール(最小)

上から順に当てはまる最初の分岐を選ぶ。

1. 変更が `*.md` / `docs/` のみ → `docs`
2. 変更が `*test*` / `*spec*` のみ → `test`
3. 既存挙動のバグ修正と判別できる → `fix`
4. 新規の追加・改修と判別できる → `feat`
5. 上記いずれでもない、または判別が曖昧 → `chore`

scope は無理に付けない(自然に決まるときだけ括弧で添える)。

## type 一覧

- `feat`: 新機能
- `fix`: バグ修正
- `docs`: ドキュメントのみ
- `refactor`: 挙動を変えない内部変更
- `test`: テスト追加・修正
- `chore`: ビルド・依存・雑多なメンテ

## フォーマット

```
<type>(<scope?>): <subject>

<body 任意・1〜3 行>
```

## 件名(subject)

- 50 文字以内が目安(`<type>(<scope>): ` を含めて)
- 命令形(英語: `add` / `fix` / `update`)
- 末尾にピリオドや句点を付けない
- scope は自然に決まるときだけ付ける(無理に付けない)
- 英語で書く

## 本文(body)

- 必要なときだけ書く。何の変更かが件名で伝わるなら省略してよい
- 72 文字で改行する
- 「なぜその変更が必要か」を中心に。「何を変えたか」は diff で読める

## 出力例

```
feat(api): add health check endpoint

Add /healthz returning 200 for liveness probes.
```

## レビュー観点

メッセージ案を出す/レビューするときは、次を順に確認する。

1. 機密情報チェック観点に該当する文字列が含まれていないか
2. type が変更内容と一致しているか
3. 件名が 50 文字以内か(目安)
4. 件名が命令形か(過去形・進行形になっていないか)
5. body が 72 文字で折り返されているか

## 注意

- このスキルは push しない。push はユーザーが別途行う
- 機密情報の防御は **二段構え**: hook がファイル名・パスを機械的にブロック(`.env`, `*.pem`, `id_rsa` 等)、skill が diff の中身を Claude の判断で確認する。両者は補完関係にある
- 機密ファイル名を含む Bash コマンド(例: `cat .env`, `git add .env.production`)はすべて PreToolUse hook が **exit 2 でブロック** する。ブロックされた場合は対象ファイルを見直す。なお `.env.example` のような共有テンプレートは hook の対象外
