#!/usr/bin/env bash
# 現在のブランチが PR のブランチと一致し、push 先がそのブランチであることを確認する。
# 一致しない場合は、push せずに stop.sh で止まり、終了コード 10 で終了する。
# 使い方: verify-branch.sh <skill> <issue> <pr>
set -euo pipefail
skill=$1
issue=$2
pr=$3
dir=$(dirname "$0")
head=$(gh api "repos/{owner}/{repo}/pulls/$pr" --jq .head.ref)
current=$(git branch --show-current)
upstream=$(git rev-parse --abbrev-ref --symbolic-full-name '@{upstream}' 2>/dev/null || true)
if [ "$current" = "$head" ] && [ "${upstream#*/}" = "$head" ]; then
  exit 0
fi
reason="作業ブランチ（${current:-なし}、push 先: ${upstream:-なし}）が PR #$pr のブランチ（$head）と一致しないため、push せずに止まった"
"$dir/stop.sh" "$skill" "$issue" "$reason"
echo "$reason" >&2
exit 10
