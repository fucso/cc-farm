#!/usr/bin/env bash
# PR のブランチをチェックアウトし、対象の Issue を着手状態にして、PR のマージ先を出力する。
# 出力: Issue 番号と PR のマージ先（base）の JSON
# 使い方: start.sh <pr>
set -euo pipefail
pr=$1
issue=$(gh pr view "$pr" --json closingIssuesReferences --jq '.closingIssuesReferences[0].number')
branch=$(gh api "repos/{owner}/{repo}/pulls/$pr" --jq .head.ref)
git fetch origin "$branch" >&2
git checkout -B "$branch" FETCH_HEAD >&2
"$(dirname "$0")/swap-label.sh" "$issue" status in-progress
base=$(gh api "repos/{owner}/{repo}/pulls/$pr" --jq .base.ref)
jq -n --argjson issue "$issue" --arg base "$base" '{issue: $issue, base: $base}'
