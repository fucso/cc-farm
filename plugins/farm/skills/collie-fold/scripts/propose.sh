#!/usr/bin/env bash
# 対象の Issue の提案の材料（タイトル、本文、種別、既存のラベル、紐付いている open な PR）を JSON で出力する。
# 使い方: propose.sh <issue>
set -euo pipefail
dir=$(dirname "$0")
issue=$1
gh api "repos/{owner}/{repo}/issues/$issue" \
  --jq '{number, title, body: (.body // ""), type: (.type.name // "Task"), labels: [.labels[].name], isPullRequest: (.pull_request != null)}' \
  | jq --argjson prs "$("$dir/open-prs.sh" "$issue")" '. + {openPrs: $prs}'
