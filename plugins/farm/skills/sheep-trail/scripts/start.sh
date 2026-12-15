#!/usr/bin/env bash
# PR のブランチをチェックアウトし、対象の Issue を着手状態にして、PR のマージ先を出力する。
# 作業ブランチが PR のブランチと一致しない場合は、push せずに止まって終了コード 10 で終了する。
# 出力: Issue 番号と PR のマージ先（base）の JSON
# 使い方: start.sh <pr>
set -euo pipefail
pr=$1
dir=$(dirname "$0")
issue=$("$dir/closing-issue.sh" "$pr")
branch=$(gh api "repos/{owner}/{repo}/pulls/$pr" --jq .head.ref)
git fetch origin "$branch" >&2
git checkout -B "$branch" --track "origin/$branch" >&2
"$dir/verify-branch.sh" trail "$issue" "$pr" >&2
"$dir/swap-label.sh" "$issue" status in-progress
base=$(gh api "repos/{owner}/{repo}/pulls/$pr" --jq .base.ref)
jq -n --argjson issue "$issue" --arg base "$base" '{issue: $issue, base: $base}'
