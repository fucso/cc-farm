#!/usr/bin/env bash
# 提案済み（proposed）の Issue の本文と、最新の方針提案を JSON で出力する。
# 対象外（open でない、proposed でない、詳細度が ready、最新の提案が方針提案でない）の場合は、状態を変えずに終了コード 10 で終了する。
# 出力: {"issue":{"number","title","body"},"proposal":{"id","body"}}
# 使い方: start.sh <issue>
set -euo pipefail
issue=$1
issue_json=$(gh api "repos/{owner}/{repo}/issues/$issue" --jq '{number, title, body: (.body // ""), state, labels: [.labels[].name]}')
if ! jq -e '.state == "open" and (.labels | index("farm:status:proposed")) and (.labels | index("farm:detail:ready") | not)' <<<"$issue_json" > /dev/null; then
  echo "Issue #$issue は採用の対象ではない" >&2
  exit 10
fi
proposal=$(gh api "repos/{owner}/{repo}/issues/$issue/comments" --paginate --jq '.[] | {id, body}' \
  | jq -sc '[.[] | select(.body | test("^<!-- farm:sheep-(sniff|survey):proposal -->"))] | last // empty')
if [ -z "$proposal" ] || ! jq -e '.body | contains("ゴール種別: 方針提案")' <<<"$proposal" > /dev/null; then
  echo "Issue #$issue の最新の提案は方針提案ではない" >&2
  exit 10
fi
jq -n --argjson issue "$issue_json" --argjson proposal "$proposal" '{issue: ($issue | {number, title, body}), proposal: $proposal}'
