#!/usr/bin/env bash
# GraphQL を使うコマンドを実行し、HTTP 403 で失敗した場合だけ、別のコマンドで再試行する。
# 403 以外のエラーは、再試行せずに失敗として扱う。
# 使い方: graphql-fallback.sh <再試行するコマンド（bash -c で実行する文字列）> <GraphQL を使うコマンド> [引数...]
set -uo pipefail
fallback=$1
shift
stdout=$(mktemp)
stderr=$(mktemp)
trap 'rm -f "$stdout" "$stderr"' EXIT
status=0
"$@" > "$stdout" 2> "$stderr" || status=$?
if [ "$status" -eq 0 ]; then
  cat "$stdout"
  exit 0
fi
if grep -q "HTTP 403" "$stderr"; then
  exec bash -c "$fallback"
fi
cat "$stdout"
cat "$stderr" >&2
exit "$status"
