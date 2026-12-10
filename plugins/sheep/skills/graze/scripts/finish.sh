#!/usr/bin/env bash
# PR を ready for review にし、Issue をレビュー待ちにする。
# GraphQL が 403 の場合は、クラウドセッション専用のルートで切り替える。
# 使い方: finish.sh <issue> <pr>
set -euo pipefail
issue=$1
pr=$2
"$(dirname "$0")/graphql-fallback.sh" "gh api -X POST repos/{owner}/{repo}/pulls/$pr/ccr/ready_for_review > /dev/null" \
  gh pr ready "$pr"
"$(dirname "$0")/swap-label.sh" "$issue" status in-review
