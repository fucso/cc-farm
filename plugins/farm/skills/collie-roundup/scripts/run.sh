#!/usr/bin/env bash
# GitHub の状態を1回スキャンし、dispatch とラベルの付け替えを行って、結果を JSON で出力する。
# 使い方: run.sh
set -euo pipefail
script_dir=$(cd "$(dirname "$0")" && pwd)
dir=$script_dir/..
stalled_minutes=$(jq .stalledInProgressMinutes "$dir/thresholds.json")
repo=$(gh api repos/{owner}/{repo} --jq .full_name)
now=$(date +%s)

issues_with() {
  gh api "repos/$repo/issues?state=open&labels=farm:status:$1" --paginate --jq '.[] | select(has("pull_request") | not) | .number'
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

# dispatch <skill> <target> <結果に載せる JSON>
# mend と trail は、セッションの開始点を対象 PR のブランチに合わせるため、dispatch の間だけ対象 PR のブランチをチェックアウトする。
dispatch() {
  local skill=$1 target=$2 entry=$3 url error err
  local prompt="/farm:sheep-$skill $target"
  err=$(mktemp)
  origin=$(git branch --show-current)
  if [ "$skill" != graze ] && ! gh pr checkout "$target" >"$err" 2>&1; then
    failed+=("$(jq -c --rawfile error "$err" '. + {error: ("対象 PR のブランチをチェックアウトできなかった: " + $error)}' <<<"$entry")")
    rm -f "$err"
    return
  fi
  if url=$("$script_dir/dispatch.sh" "$prompt" 2>"$err"); then
    dispatched+=("$(jq -c --arg url "$url" '. + {url: $url}' <<<"$entry")")
  else
    error=$(cat "$err")
    failed+=("$(jq -c --arg error "$error" '. + {error: $error}' <<<"$entry")")
  fi
  [ -z "$origin" ] || git checkout -q "$origin"
  rm -f "$err"
}

dispatched=()
failed=()
relabeled=()
stalled=()

for n in $(issues_with needs-human); do
  result=$("$script_dir/responded.sh" "$n")
  if [ "$(jq .responded <<<"$result")" = true ]; then
    to=$(jq -r 'if .pr then "in-review" else "ready" end' <<<"$result")
    "$script_dir/swap-label.sh" "$n" status "$to"
    relabeled+=("{\"issue\":$n,\"to\":\"$to\"}")
  fi
done

for n in $(issues_with ready); do
  if [ "$(unready_blockers "$n")" -gt 0 ]; then
    "$script_dir/swap-label.sh" "$n" status blocked
    relabeled+=("{\"issue\":$n,\"to\":\"blocked\"}")
  else
    dispatch graze "$n" "{\"skill\":\"graze\",\"issue\":$n}"
  fi
done

for n in $(issues_with blocked); do
  if [ "$(unready_blockers "$n")" -eq 0 ]; then
    dispatch graze "$n" "{\"skill\":\"graze\",\"issue\":$n}"
  fi
done

for n in $(issues_with in-review); do
  pr=$("$script_dir/open-prs.sh" "$n" | jq -r '.[0].number // empty')
  if [ -n "$pr" ] && [ "$("$script_dir/threads.sh" "$pr" | jq length)" -gt 0 ]; then
    dispatch mend "$pr" "{\"skill\":\"mend\",\"issue\":$n,\"pr\":$pr}"
  elif [ -n "$pr" ] && [ "$(behind_by "$pr")" -gt 0 ]; then
    dispatch trail "$pr" "{\"skill\":\"trail\",\"issue\":$n,\"pr\":$pr}"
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
  --argjson failed "$(join "${failed[@]}")" \
  --argjson relabeled "$(join "${relabeled[@]}")" \
  --argjson stalled "$(join "${stalled[@]}")" \
  --argjson needsHuman "$needs_human" \
  '{dispatched: $dispatched, failed: $failed, relabeled: $relabeled, stalledInProgress: $stalled, needsHuman: $needsHuman}'
