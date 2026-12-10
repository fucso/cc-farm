#!/usr/bin/env bash
# PR 本文末尾に Closes を追記し、ドラフトでなければドラフトに戻す。
# GraphQL が 403 の場合は、クラウドセッション専用のルートで切り替える。
# 使い方: prepare-pr.sh <issue> <pr>
set -euo pipefail
issue=$1
pr=$2
body=$(gh api "repos/{owner}/{repo}/pulls/$pr" --jq .body)
if ! grep -qE "Closes #$issue\b" <<< "$body"; then
  gh api -X PATCH "repos/{owner}/{repo}/pulls/$pr" -f body="$body"$'\n\n'"Closes #$issue" > /dev/null
fi
if [ "$(gh api "repos/{owner}/{repo}/pulls/$pr" --jq .draft)" = "false" ]; then
  "$(dirname "$0")/graphql-fallback.sh" "gh api -X POST repos/{owner}/{repo}/pulls/$pr/ccr/convert_to_draft > /dev/null" \
    gh pr ready "$pr" --undo
fi
