#!/usr/bin/env bash
# 現在のブランチからドラフトの PR を base あてに作成し、番号を JSON で出力する。
# 出力: {"pr":N}
# 本文に「## pstack 実施記録」の節が無い場合は、PR を作成せずに非ゼロで終了する。
# 使い方: create-pr.sh <base> <title> <body-file>
set -euo pipefail
base=$1
title=$2
body_file=$3
if ! grep -qx '## pstack 実施記録' "$body_file"; then
  echo '本文に「## pstack 実施記録」の節が無い: '"$body_file" >&2
  exit 1
fi
gh api repos/{owner}/{repo}/pulls \
  -f title="$title" \
  -F body=@"$body_file" \
  -f head="$(git branch --show-current)" \
  -f base="$base" \
  -F draft=true \
  --jq '{pr: .number}'
