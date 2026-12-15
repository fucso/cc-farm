#!/usr/bin/env bash
# 現在のブランチからドラフトの PR を base あてに作成し、番号を JSON で出力する。
# 出力: {"pr":N}
# 使い方: create-pr.sh <base> <title> <body-file>
set -euo pipefail
base=$1
title=$2
body_file=$3
gh api repos/{owner}/{repo}/pulls \
  -f title="$title" \
  -F body=@"$body_file" \
  -f head="$(git branch --show-current)" \
  -f base="$base" \
  -F draft=true \
  --jq '{pr: .number}'
