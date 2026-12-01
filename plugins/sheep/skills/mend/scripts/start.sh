#!/usr/bin/env bash
# PR のブランチをチェックアウトし、対象の Issue を着手状態にして、Issue 番号を出力する。
# 使い方: start.sh <pr>
set -euo pipefail
dir=$(dirname "$0")
pr=$1
issue=$(gh pr view "$pr" --json closingIssuesReferences --jq '.closingIssuesReferences[0].number')
gh pr checkout "$pr"
"$dir/../../graze/scripts/set-status.sh" "$issue" in-progress
echo "$issue"
