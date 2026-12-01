#!/usr/bin/env bash
# Issue をレビュー待ちに戻し、changes requested を出したレビュワーに再レビューを依頼する。
# 使い方: finish.sh <issue> <pr>
set -euo pipefail
dir=$(dirname "$0")
issue=$1
pr=$2
"$dir/../../graze/scripts/set-status.sh" "$issue" in-review
reviewers=$(gh pr view "$pr" --json latestReviews \
  --jq '[.latestReviews[] | select(.state == "CHANGES_REQUESTED") | .author.login] | join(",")')
if [ -n "$reviewers" ]; then
  gh pr edit "$pr" --add-reviewer "$reviewers"
fi
