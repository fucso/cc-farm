#!/usr/bin/env bash
# 調査の入力になる Issue 本文と、全コメントを JSON で出力する。
# 使い方: read-issue.sh <issue>
set -euo pipefail
issue=$1
jq -n \
  --argjson issue "$(gh api "repos/{owner}/{repo}/issues/$issue" --jq '{number, title, body, state, labels: [.labels[].name]}')" \
  --argjson comments "$(gh api "repos/{owner}/{repo}/issues/$issue/comments" --paginate --jq '.[] | {author: .user.login, created_at, body}' | jq -s .)" \
  '{issue: $issue, comments: $comments}'
