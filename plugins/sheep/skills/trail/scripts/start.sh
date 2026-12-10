#!/usr/bin/env bash
# PR のブランチをチェックアウトし、対象の Issue を着手状態にして、PR のマージ先を出力する。
# 作業ブランチが PR のブランチと一致しない場合は、push せずに止まって非ゼロで終了する。
# 出力: Issue 番号と PR のマージ先（base）の JSON
# 使い方: start.sh <pr>
set -euo pipefail
pr=$1
dir=$(dirname "$0")
issue=$(gh pr view "$pr" --json closingIssuesReferences --jq '.closingIssuesReferences[0].number')
branch=$(gh api "repos/{owner}/{repo}/pulls/$pr" --jq .head.ref)
git fetch origin "$branch" >&2
git checkout -B "$branch" --track "origin/$branch" >&2
"$dir/verify-branch.sh" trail "$issue" "$pr" >&2
"$dir/swap-label.sh" "$issue" status in-progress
base=$(gh api "repos/{owner}/{repo}/pulls/$pr" --jq .base.ref)
jq -n --argjson issue "$issue" --arg base "$base" '{issue: $issue, base: $base}'
