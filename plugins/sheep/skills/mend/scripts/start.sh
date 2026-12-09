#!/usr/bin/env bash
# PR のブランチをチェックアウトし、対象の Issue を着手状態にして、Issue 番号を出力する。
# 使い方: start.sh <pr>
set -euo pipefail
pr=$1
issue=$(gh pr view "$pr" --json closingIssuesReferences --jq '.closingIssuesReferences[0].number')
branch=$(gh api "repos/{owner}/{repo}/pulls/$pr" --jq .head.ref)
git fetch origin "$branch"
git checkout -B "$branch" FETCH_HEAD
"$(dirname "$0")/swap-label.sh" "$issue" status in-progress
echo "$issue"
