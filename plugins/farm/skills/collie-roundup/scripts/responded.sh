#!/usr/bin/env bash
# needs-human の Issue に、人間が応答したかを判定し、結果と付け替え先の PR を JSON で出力する。
# 応答とみなす条件:
#   - Issue の open な PR に、対応対象のレビュースレッドがある。
#   - 最新の farm:(graze|mend|trail|stack):needs-human コメントより後に、farm のマーカーを持たないコメントがある。
# 使い方: responded.sh <issue>
set -euo pipefail
issue=$1
dir=$(dirname "$0")
pr=$("$dir/open-prs.sh" "$issue" | jq -r '.[0].number // empty')
responded=false
if [ -n "$pr" ] && [ "$("$dir/threads.sh" "$pr" | jq length)" -gt 0 ]; then
  responded=true
elif gh api "repos/{owner}/{repo}/issues/$issue/comments" --paginate --jq '.[]' | jq -es '
  (map(.body) | map(test("<!-- farm:(graze|mend|trail|stack):needs-human -->")) | rindex(true)) as $stop
  | $stop != null and (.[$stop + 1:] | any(.body | contains("<!-- farm:") | not))' | grep -qx true; then
  responded=true
fi
jq -n --argjson responded "$responded" --arg pr "$pr" '{responded: $responded, pr: ($pr | tonumber? )}'
