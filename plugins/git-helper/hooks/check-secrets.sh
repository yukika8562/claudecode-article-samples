#!/usr/bin/env bash
# Bash コマンド引数に機密ファイル名らしきトークンがあれば exit 2 でブロックする。
# サンプル用の最小実装。

set -uo pipefail

input="$(cat)"
tool_name=$(printf '%s' "$input" | jq -r '.tool_name // ""')
command=$(printf '%s' "$input" | jq -r '.tool_input.command // ""')

if [ "$tool_name" != "Bash" ]; then
  exit 0
fi
[ -z "$command" ] && exit 0

matches_sensitive() {
  local token="$1"
  case "$token" in
    *.env|*.env.local|*.env.production|*.env.prod|*.env.staging|*.env.stg|*.env.dev|*.env.development) return 0 ;;
    *id_rsa|*id_ed25519) return 0 ;;
    *.pem) return 0 ;;
    *private_key*) return 0 ;;
  esac
  return 1
}

# 単純な空白分割。シェルのクォート完全解析はせず、トークンに残ったクォートだけ剥がす。
hits=()
read -ra tokens <<<"$command"
for t in "${tokens[@]}"; do
  t="${t//\"/}"
  t="${t//\'/}"
  if matches_sensitive "$t"; then
    hits+=("$t")
  fi
done

if [ ${#hits[@]} -eq 0 ]; then
  exit 0
fi

{
  echo "[git-helper] 機密ファイル名らしきパターンを検出しました(教材用の簡易チェック)。"
  echo "検出トークン: ${hits[*]}"
  echo "対象コマンド: ${command}"
  echo "意図したコミットの場合は、本 hook を一時的に無効化するかパターン定義を調整してください。"
} >&2
exit 2
