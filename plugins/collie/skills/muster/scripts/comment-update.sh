#!/usr/bin/env bash
# 変更履歴のコメントを Issue に残す。
# 使い方: comment-update.sh <issue> <body-file>
set -euo pipefail
issue=$1
body_file=$2
{
  echo "<!-- farm:muster:updated -->"
  cat "$body_file"
} | gh issue comment "$issue" --body-file -
