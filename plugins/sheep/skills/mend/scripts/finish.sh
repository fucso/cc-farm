#!/usr/bin/env bash
# 終わり方を処理する。
# 通常: Issue をレビュー待ちに戻し、changes requested を出したレビュワーに再レビューを依頼する。
# --question: Issue を人間の判断待ちにし、再レビュー依頼は出さない。
# 使い方: finish.sh <issue> <pr> [--question]
set -euo pipefail
issue=$1
pr=$2
if [ "${3:-}" = "--question" ]; then
  "$(dirname "$0")/../../graze/scripts/swap-label.sh" "$issue" status needs-human
  exit 0
fi
"$(dirname "$0")/../../graze/scripts/swap-label.sh" "$issue" status in-review
reviewers=$(gh pr view "$pr" --json latestReviews \
  --jq '[.latestReviews[] | select(.state == "CHANGES_REQUESTED") | .author.login] | join(",")')
if [ -n "$reviewers" ]; then
  gh pr edit "$pr" --add-reviewer "$reviewers"
fi
