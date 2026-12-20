#!/usr/bin/env bash
# Issue の本文を更新し、変更履歴をコメントに残す。
# 使い方: update.sh <issue> <body-file> <history-file>
set -euo pipefail
issue=$1
body_file=$2
history_file=$3
gh api -X PATCH "repos/{owner}/{repo}/issues/$issue" -F body=@"$body_file" > /dev/null
{
  echo "<!-- farm:muster:updated -->"
  cat "$history_file"
} | gh api -X POST "repos/{owner}/{repo}/issues/$issue/comments" -F body=@- > /dev/null
