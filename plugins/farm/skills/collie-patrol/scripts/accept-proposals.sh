#!/usr/bin/env bash
# 提案済み（proposed）の Issue のうち、shepherd が承認した方針提案を Issue 本文に反映し、ready にする。
# 承認は、提案コメントへの shepherd の +1 リアクション、または提案コメント以降の shepherd のコメントのうち定型文を含むもの。
# 出力: {"accepted":[Issue番号],"failed":[{"issue":Issue番号,"error":原因}]}
# 使い方: accept-proposals.sh
set -euo pipefail
script_dir=$(cd "$(dirname "$0")" && pwd)
approval=$script_dir/../approval.json
repo=$(gh api repos/{owner}/{repo} --jq .full_name)
shepherd=$(gh api "repos/$repo" --jq .owner.login)

accepted=()
failed=()

# approved <issue> <comment-id> <comments-json>: 承認があれば 0 を返す。
approved() {
  local issue=$1 id=$2 comments=$3
  if gh api "repos/$repo/issues/comments/$id/reactions" --paginate \
    --jq "[.[] | select(.content == \"$(jq -r .reaction "$approval")\" and .user.login == \"$shepherd\")] | length" | grep -qv '^0$'; then
    return 0
  fi
  jq -e --argjson id "$id" --arg shepherd "$shepherd" --slurpfile a "$approval" '
    [.[] | select(.id > $id and .user.login == $shepherd and (.body as $b | $a[0].phrases | any(. as $p | $b | contains($p))))] | length > 0
  ' <<<"$comments" > /dev/null
}

for issue in $(gh api "repos/$repo/issues?state=open&labels=farm:status:proposed" --paginate \
  --jq '.[] | select(has("pull_request") | not) | select([.labels[].name] | index("farm:detail:ready") | not) | .number'); do
  comments=$(gh api "repos/$repo/issues/$issue/comments" --paginate --jq '.[] | {id, body, user: {login: .user.login}}' | jq -s .)
  proposal=$(jq -c '[.[] | select(.body | test("^<!-- farm:sheep-(sniff|survey):proposal -->"))] | last // empty' <<<"$comments")
  [ -n "$proposal" ] || continue
  jq -e '.body | contains("ゴール種別: 方針提案")' <<<"$proposal" > /dev/null || continue
  id=$(jq -r .id <<<"$proposal")
  approved "$issue" "$id" "$comments" || continue

  work=$(mktemp -d)
  if error=$(
    set -e
    jq -r .body <<<"$proposal" | sed '1{/^<!-- farm:/d}' > "$work/proposal.md"
    gh api "repos/$repo/issues/$issue" --jq '.body // ""' > "$work/old.md"
    "$script_dir/reflect-policy.sh" "$work/old.md" "$work/proposal.md" > "$work/body.md"
    echo "承認された方針提案（コメント $id）を本文に反映した。" > "$work/history.md"
    "$script_dir/update.sh" "$issue" "$work/body.md" "$work/history.md"
    "$script_dir/set-detail.sh" "$issue" ready
    "$script_dir/swap-label.sh" "$issue" status ready
  ) 2>&1; then
    accepted+=("$issue")
  else
    failed+=("$(jq -nc --argjson issue "$issue" --arg error "$error" '{issue: $issue, error: $error}')")
  fi
  rm -rf "$work"
done

join() { local IFS=,; echo "[$*]"; }
jq -n --argjson accepted "$(join "${accepted[@]}")" --argjson failed "$(join "${failed[@]}")" '{accepted: $accepted, failed: $failed}'
