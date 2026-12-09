#!/usr/bin/env bash
# 対象の Issue ごとに、提案の材料（タイトル、本文、種別、既存のラベル、紐付いている open な PR）を JSON 配列で出力する。
# 使い方: propose.sh <issue>...
set -euo pipefail
dir=$(dirname "$0")
for issue in "$@"; do
  gh api "repos/{owner}/{repo}/issues/$issue" \
    --jq '{number, title, body: (.body // ""), type: (.type.name // "Task"), labels: [.labels[].name], isPullRequest: (.pull_request != null)}' \
    | jq --argjson prs "$("$dir/open-prs.sh" "$issue")" '. + {openPrs: $prs}'
done | jq -s .
