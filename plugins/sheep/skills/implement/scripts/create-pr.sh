#!/usr/bin/env bash
# 現在のブランチからドラフトの PR を作成し、番号を出力する。
# 使い方: create-pr.sh <title> <body-file>
set -euo pipefail
title=$1
body_file=$2
base=$(gh api repos/{owner}/{repo} --jq .default_branch)
gh api repos/{owner}/{repo}/pulls \
  -f title="$title" \
  -F body=@"$body_file" \
  -f head="$(git branch --show-current)" \
  -f base="$base" \
  -F draft=true \
  --jq .number
