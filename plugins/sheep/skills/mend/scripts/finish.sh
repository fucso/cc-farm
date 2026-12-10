#!/usr/bin/env bash
# 終わり方を処理する。
# 通常: Issue をレビュー待ちに戻し、changes requested を出したレビュワーに再レビューを依頼する。
# --question: Issue を人間の判断待ちにし、再レビュー依頼は出さない。
# 使い方: finish.sh <issue> <pr> [--question]
set -euo pipefail
issue=$1
pr=$2
if [ "${3:-}" = "--question" ]; then
  "$(dirname "$0")/swap-label.sh" "$issue" status needs-human
  exit 0
fi
"$(dirname "$0")/swap-label.sh" "$issue" status in-review
reviewers=$(gh api "repos/{owner}/{repo}/pulls/$pr/reviews" --paginate --jq '.[]' | jq -rs '
  map(select(.state != "COMMENTED" and .state != "PENDING"))
  | group_by(.user.login)
  | map(max_by(.submitted_at))
  | map(select(.state == "CHANGES_REQUESTED") | .user.login)
  | .[]')
if [ -n "$reviewers" ]; then
  args=()
  while IFS= read -r reviewer; do
    args+=(-f "reviewers[]=$reviewer")
  done <<< "$reviewers"
  gh api -X POST "repos/{owner}/{repo}/pulls/$pr/requested_reviewers" "${args[@]}" > /dev/null
fi
