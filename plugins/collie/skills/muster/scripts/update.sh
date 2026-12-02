#!/usr/bin/env bash
# Issue の本文を更新し、変更履歴をコメントに残す。
# 使い方: update.sh <issue> <body-file> <history-file>
set -euo pipefail
issue=$1
body_file=$2
history_file=$3
gh issue edit "$issue" --body-file "$body_file"
{
  echo "<!-- farm:muster:updated -->"
  cat "$history_file"
} | gh issue comment "$issue" --body-file -
