#!/usr/bin/env bash
# GitHub の状態を1回スキャンし、dispatch とラベルの付け替えを行って、結果を JSON で出力する。
# 使い方: run.sh
set -euo pipefail
dir=$(cd "$(dirname "$0")/.." && pwd)
stalled_minutes=$(jq .stalledInProgressMinutes "$dir/thresholds.json")
repo=$(gh repo view --json nameWithOwner --jq .nameWithOwner)
now=$(date +%s)

issues_with() {
  gh issue list --state open --label "farm:status:$1" --limit 200 --json number --jq '.[].number'
}

open_blockers() {
  gh api "repos/$repo/issues/$1/dependencies/blocked_by" --paginate --jq '[.[] | select(.state == "open")] | length' | jq -s 'add // 0'
}

dispatch() {
  local skill=$1 target=$2 issue=$3
  local prompt="AGENTS.md を読み、そのルールに従うこと。次のコマンドでプラグインをインストールすること。
claude plugin marketplace add michael-denyer/pstack-claude
claude plugin marketplace add $repo
claude plugin install sheep@cc-farm
その後、/sheep:$skill $target を実行すること。"
  claude --cloud "$prompt" >&2
  farm-swap-label "$issue" status in-progress
}

dispatched=()
relabeled=()
stalled=()

for n in $(issues_with ready); do
  if [ "$(open_blockers "$n")" -gt 0 ]; then
    farm-swap-label "$n" status blocked
    relabeled+=("{\"issue\":$n,\"to\":\"blocked\"}")
  else
    dispatch graze "$n" "$n"
    dispatched+=("{\"skill\":\"graze\",\"issue\":$n}")
  fi
done

for n in $(issues_with blocked); do
  if [ "$(open_blockers "$n")" -eq 0 ]; then
    farm-swap-label "$n" status ready
    relabeled+=("{\"issue\":$n,\"to\":\"ready\"}")
  fi
done

for n in $(issues_with in-review); do
  pr=$(gh pr list --state open --json number,closingIssuesReferences \
    --jq "[.[] | select(any(.closingIssuesReferences[]; .number == $n)) | .number][0] // empty")
  if [ -n "$pr" ] && [ "$(farm-mend-threads "$pr" | jq length)" -gt 0 ]; then
    dispatch mend "$pr" "$n"
    dispatched+=("{\"skill\":\"mend\",\"issue\":$n,\"pr\":$pr}")
  fi
done

for n in $(issues_with in-progress); do
  since=$(gh api "repos/$repo/issues/$n/timeline" --paginate \
    --jq '.[] | select(.event == "labeled" and .label.name == "farm:status:in-progress") | .created_at' | tail -n1)
  if [ -n "$since" ] && [ $(( (now - $(date -d "$since" +%s)) / 60 )) -ge "$stalled_minutes" ]; then
    stalled+=("{\"issue\":$n,\"since\":\"$since\"}")
  fi
done

needs_human=$(issues_with needs-human | jq -s .)

join() { local IFS=,; echo "[$*]"; }
jq -n \
  --argjson dispatched "$(join "${dispatched[@]}")" \
  --argjson relabeled "$(join "${relabeled[@]}")" \
  --argjson stalled "$(join "${stalled[@]}")" \
  --argjson needsHuman "$needs_human" \
  '{dispatched: $dispatched, relabeled: $relabeled, stalledInProgress: $stalled, needsHuman: $needsHuman}'
