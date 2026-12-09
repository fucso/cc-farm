#!/usr/bin/env bash
# PR のブランチをチェックアウトし、対象の Issue を着手状態にして、マージ先と依存先の PR を取り込む。
# マージ先が closed になった依存先のブランチであれば、マージ先を既定ブランチに付け替える。
# 出力: 1行目に Issue 番号、2行目に取り込んだ依存先の PR の JSON
# 使い方: start.sh <pr>
set -euo pipefail
pr=$1
dir=$(dirname "$0")
issue=$(gh pr view "$pr" --json closingIssuesReferences --jq '.closingIssuesReferences[0].number')
gh pr checkout "$pr"
"$dir/swap-label.sh" "$issue" status in-progress
default=$(gh api "repos/{owner}/{repo}" --jq .default_branch)
base=$(gh api "repos/{owner}/{repo}/pulls/$pr" --jq .base.ref)
if [ "$base" != "$default" ] && [ -n "$(gh api "repos/{owner}/{repo}/pulls?state=closed&per_page=100" --paginate --jq ".[] | select(.head.ref == \"$base\") | .number")" ]; then
  gh api -X PATCH "repos/{owner}/{repo}/pulls/$pr" -f base="$default" > /dev/null
  base=$default
fi
echo "$issue"
"$dir/merge-upstream.sh" "$issue" "$base"
