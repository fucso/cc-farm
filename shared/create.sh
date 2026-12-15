#!/usr/bin/env bash
# Issue を起票し、番号を JSON で出力する。
# 出力: {"issue":N}
# 使い方: create.sh <title> <body-file> <type>   例: create.sh "タイトル" body.md Task
set -euo pipefail
title=$1
body_file=$2
type=$3
gh api repos/{owner}/{repo}/issues \
  -f title="$title" \
  -F body=@"$body_file" \
  -f type="$type" \
  --jq '{issue: .number}'
