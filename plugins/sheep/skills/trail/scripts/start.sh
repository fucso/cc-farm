#!/usr/bin/env bash
# PR のブランチをチェックアウトし、対象の Issue を着手状態にして、PR のマージ先を出力する。
# 出力: 1行目に Issue 番号、2行目に PR のマージ先（base）
# 使い方: start.sh <pr>
set -euo pipefail
pr=$1
issue=$(gh pr view "$pr" --json closingIssuesReferences --jq '.closingIssuesReferences[0].number')
gh pr checkout "$pr" >&2
"$(dirname "$0")/swap-label.sh" "$issue" status in-progress
echo "$issue"
gh api "repos/{owner}/{repo}/pulls/$pr" --jq .base.ref
