#!/usr/bin/env bash
# 提案済み（proposed）の Issue の最新の方針提案を、Issue 本文に反映して ready にする。
# 対象外（open でない、proposed でない、ready 済み、最新の提案が方針提案でない）の場合は、状態を変えずに終了コード 10 で終了する。
# 出力: {"issue":Issue番号,"comment":反映した提案コメントの ID}
# 使い方: accept.sh <issue>
set -euo pipefail
dir=$(dirname "$0")
issue=$1
issue_json=$(gh api "repos/{owner}/{repo}/issues/$issue" --jq '{state, body: (.body // ""), labels: [.labels[].name]}')
if ! jq -e '.state == "open" and (.labels | index("farm:status:proposed")) and (.labels | index("farm:detail:ready") | not)' <<<"$issue_json" > /dev/null; then
  echo "Issue #$issue は反映の対象ではない" >&2
  exit 10
fi
proposal=$(gh api "repos/{owner}/{repo}/issues/$issue/comments" --paginate --jq '.[] | {id, body}' \
  | jq -sc '[.[] | select(.body | test("^<!-- farm:sheep-(sniff|survey):proposal -->"))] | last // empty')
if [ -z "$proposal" ] || ! jq -e '.body | contains("ゴール種別: 方針提案")' <<<"$proposal" > /dev/null; then
  echo "Issue #$issue の最新の提案は方針提案ではない" >&2
  exit 10
fi
id=$(jq -r .id <<<"$proposal")
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
jq -r .body <<<"$proposal" | sed '1{/^<!-- farm:/d}' > "$work/proposal.md"
jq -r .body <<<"$issue_json" > "$work/old.md"
"$dir/reflect-policy.sh" "$work/old.md" "$work/proposal.md" > "$work/body.md"
echo "方針提案（コメント $id）を本文に反映した。" > "$work/history.md"
"$dir/update.sh" "$issue" "$work/body.md" "$work/history.md"
"$dir/set-detail.sh" "$issue" ready
"$dir/swap-label.sh" "$issue" status ready
jq -n --argjson issue "$issue" --argjson comment "$id" '{issue: $issue, comment: $comment}'
