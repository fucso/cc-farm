#!/usr/bin/env bash
# GitHub の状態を1回スキャンし、dispatch とラベルの付け替えを行って、結果を JSON で出力する。
# 使い方: run.sh
set -euo pipefail
script_dir=$(cd "$(dirname "$0")" && pwd)
dir=$script_dir/..
stalled_minutes=$(jq .stalledInProgressMinutes "$dir/thresholds.json")
repo=$(gh repo view --json nameWithOwner --jq .nameWithOwner)
now=$(date +%s)

issues_with() {
  gh issue list --state open --label "farm:status:$1" --limit 200 --json number --jq '.[].number'
}

unready_blockers() {
  gh api "repos/$repo/issues/$1/dependencies/blocked_by" --paginate \
    --jq '[.[] | select(.state == "open" and all(.labels[]; .name != "farm:status:in-review"))] | length' | jq -s 'add // 0'
}

behind_by() {
  local base head
  read -r base head < <(gh api "repos/$repo/pulls/$1" --jq '"\(.base.ref) \(.head.sha)"')
  gh api "repos/$repo/compare/$head...$base" --jq .ahead_by 2>/dev/null || echo 0
}

dispatch() {
  local skill=$1 target=$2
  local prompt="AGENTS.md を読み、そのルールに従うこと。次のコマンドでプラグインをインストールすること。
claude plugin marketplace add michael-denyer/pstack-claude
claude plugin marketplace add $repo
claude plugin install sheep@cc-farm
その後、/sheep:$skill $target を実行すること。"
  claude --cloud "$prompt" >&2
}

dispatched=()
relabeled=()
stalled=()

for n in $(issues_with ready); do
  if [ "$(unready_blockers "$n")" -gt 0 ]; then
    "$script_dir/swap-label.sh" "$n" status blocked
    relabeled+=("{\"issue\":$n,\"to\":\"blocked\"}")
  else
    dispatch graze "$n"
    dispatched+=("{\"skill\":\"graze\",\"issue\":$n}")
  fi
done

for n in $(issues_with blocked); do
  if [ "$(unready_blockers "$n")" -eq 0 ]; then
    dispatch graze "$n"
    dispatched+=("{\"skill\":\"graze\",\"issue\":$n}")
  fi
done

for n in $(issues_with in-review); do
  pr=$(gh pr list --state open --json number,closingIssuesReferences \
    --jq "[.[] | select(any(.closingIssuesReferences[]; .number == $n)) | .number][0] // empty")
  if [ -n "$pr" ] && [ "$("$script_dir/threads.sh" "$pr" | jq length)" -gt 0 ]; then
    dispatch mend "$pr"
    dispatched+=("{\"skill\":\"mend\",\"issue\":$n,\"pr\":$pr}")
  elif [ -n "$pr" ] && [ "$(behind_by "$pr")" -gt 0 ]; then
    dispatch trail "$pr"
    dispatched+=("{\"skill\":\"trail\",\"issue\":$n,\"pr\":$pr}")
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
