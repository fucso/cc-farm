#!/usr/bin/env bash
# PR のブランチをチェックアウトし、対象の Issue を着手状態にして、Issue 番号を出力する。
# 使い方: start.sh <pr>
set -euo pipefail
pr=$1
issue=$(gh pr view "$pr" --json closingIssuesReferences --jq '.closingIssuesReferences[0].number')
gh pr checkout "$pr"
"$(dirname "$0")/../../graze/scripts/swap-label.sh" "$issue" status in-progress
echo "$issue"
