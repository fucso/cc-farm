#!/usr/bin/env bash
# PR が閉じる Issue の番号を出力する。
# 先に closingIssuesReferences で探し、空であれば本文の Closes などのキーワードで探す。
# GraphQL が 403 の場合は、本文のキーワードだけで探す。
# 使い方: closing-issue.sh <pr>
set -euo pipefail
pr=$1
dir=$(dirname "$0")
pr_json=$("$dir/graphql-fallback.sh" \
  "gh api repos/{owner}/{repo}/pulls/$pr --jq '{closingIssuesReferences: [], body}'" \
  gh pr view "$pr" --json closingIssuesReferences,body)
jq -r '
  .closingIssuesReferences[0].number
  // ((.body // "") | capture("(?i)(close[sd]?|fix(e[sd]?)?|resolve[sd]?)\\s*:?\\s*#(?<n>[0-9]+)") | .n)
  // empty
' <<< "$pr_json"
