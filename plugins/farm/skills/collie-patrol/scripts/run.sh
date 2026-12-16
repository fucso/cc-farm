#!/usr/bin/env bash
# 全 open Issue を詳細度とステータスで集計し、調査待ちの Issue に調査を、提案済みの Issue に再調査または本文への反映を dispatch して、結果を JSON で出力する。
# 使い方: run.sh
set -euo pipefail
script_dir=$(cd "$(dirname "$0")" && pwd)
stuck_minutes=$(jq .investigatingStuckMinutes "$script_dir/../thresholds.json")
repo=$(gh api repos/{owner}/{repo} --jq .full_name)
now=$(date +%s)

issues=$(gh api "repos/$repo/issues?state=open" --paginate --jq '.[] | select(has("pull_request") | not) | {number, labels: [.labels[].name]}' | jq -s .)

# dispatch <issue> <skill>
dispatch() {
  local n=$1 skill=$2 url err error
  err=$(mktemp)
  if url=$("$script_dir/dispatch-skill.sh" "$skill" "$n" 2>"$err"); then
    dispatched+=("$(jq -nc --argjson issue "$n" --arg url "$url" '{issue: $issue, url: $url}')")
  else
    error=$(cat "$err")
    failed+=("$(jq -nc --argjson issue "$n" --arg error "$error" '{issue: $issue, error: $error}')")
  fi
  rm -f "$err"
}

dispatched=()
failed=()
stuck=()

for n in $(jq -r '.[] | select(.labels | index("farm:status:needs-investigation")) | select(.labels | index("farm:kind:concept") | not) | .number' <<<"$issues"); do
  dispatch "$n" sheep-sniff
done

for n in $(jq -r '.[] | select(.labels | index("farm:status:needs-investigation")) | select(.labels | index("farm:kind:concept")) | .number' <<<"$issues"); do
  dispatch "$n" sheep-survey
done

for n in $(jq -r '.[] | select(.labels | index("farm:status:investigating")) | .number' <<<"$issues"); do
  since=$(gh api "repos/$repo/issues/$n/timeline" --paginate \
    --jq '.[] | select(.event == "labeled" and .label.name == "farm:status:investigating") | .created_at' | tail -n1)
  if [ -n "$since" ] && [ $(( (now - $(date -d "$since" +%s)) / 60 )) -ge "$stuck_minutes" ]; then
    stuck+=("$(jq -nc --argjson issue "$n" --arg since "$since" '{issue: $issue, since: $since}')")
  fi
done

classified=$("$script_dir/classify-proposed.sh")
for skill in sniff survey; do
  for n in $(jq -r ".$skill[]" <<<"$classified"); do
    dispatch "$n" "sheep-$skill"
  done
done
for n in $(jq -r '.accept[]' <<<"$classified"); do
  dispatch "$n" sheep-accept
done
proposed=$(jq -c --argjson c "$classified" '[.[] | select(.labels | index("farm:status:proposed")) | .number] - ($c.sniff + $c.survey + $c.accept)' <<<"$issues")

counts=$(jq -c '
  def pick($prefix): [.labels[] | select(startswith($prefix)) | ltrimstr($prefix)][0] // "none";
  map({detail: pick("farm:detail:"), status: pick("farm:status:")})
  | group_by([.detail, .status])
  | map({detail: .[0].detail, status: .[0].status, count: length})' <<<"$issues")

join() { local IFS=,; echo "[$*]"; }
jq -n \
  --argjson counts "$counts" \
  --argjson dispatched "$(join "${dispatched[@]}")" \
  --argjson failed "$(join "${failed[@]}")" \
  --argjson stuck "$(join "${stuck[@]}")" \
  --argjson proposed "$proposed" \
  '{counts: $counts, dispatched: $dispatched, failed: $failed, stuckInvestigating: $stuck, awaitingMuster: $proposed}'
