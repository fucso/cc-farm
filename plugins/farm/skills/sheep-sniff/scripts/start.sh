#!/usr/bin/env bash
# Issue を確認し、open であれば investigating に付け替えて、調査の入力になる Issue 本文と全コメントを JSON で出力する。
# Issue が open でない場合は、状態を変えずに終了コード 10 で終了する。
# 使い方: start.sh <issue>
set -euo pipefail
issue=$1
dir=$(dirname "$0")
issue_json=$(gh api "repos/{owner}/{repo}/issues/$issue" --jq '{number, title, body, state, labels: [.labels[].name]}')
if [ "$(jq -r .state <<< "$issue_json")" != "open" ]; then
  echo "Issue #$issue は open ではない" >&2
  exit 10
fi
"$dir/swap-label.sh" "$issue" status investigating
comments=$(gh api "repos/{owner}/{repo}/issues/$issue/comments" --paginate --jq '.[] | {author: .user.login, created_at, body}' | jq -s .)
jq -n --argjson issue "$issue_json" --argjson comments "$comments" '{issue: $issue, comments: $comments}'
