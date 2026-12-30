#!/usr/bin/env bash
# Issue が属する構想 Issue のタスクの PR を調べ、Stack にまとめる計画を JSON で出力する。
# 出力: {"status":"skip"|"blocked"|"create"|"append", "reason":"...", "stack":[{issue,pr,branch,base}]（下から順。create と append のみ）, "stackNumber":N（append のみ）, "add":[PR番号]（append のみ）}
#   skip: 対象外、または同じ構成の Stack が作成済み。何もしない。
#   blocked: 揃っているが、Stack を作れない・足せない。reason を報告する。
#   create: 新しい Stack を作る。
#   append: 既存の Stack の一番上に add を足す。
# 終了コード: create と append は 0、skip と blocked は 10。
# 使い方: stack-plan.sh <issue>
set -euo pipefail
issue=$1
dir=$(dirname "$0")

finish() {
  jq -n --arg status "$1" --arg reason "$2" '{status: $status, reason: $reason}'
  exit 10
}

if ! parent=$(gh api "repos/{owner}/{repo}/issues/$issue/parent" --jq .number 2>&1); then
  grep -q "HTTP 404" <<< "$parent" && finish skip "Issue #$issue は構想 Issue の sub-issue ではない"
  finish blocked "親の Issue の取得に失敗した: $parent"
fi
labels=$(gh api "repos/{owner}/{repo}/issues/$parent" --jq '.labels[].name') || finish blocked "親の Issue #$parent の取得に失敗した"
grep -qx 'farm:kind:concept' <<< "$labels" || finish skip "親の Issue #$parent は構想 Issue ではない"
repo=$(gh api repos/{owner}/{repo} --jq .full_name)

tasks=$(gh api "repos/{owner}/{repo}/issues/$parent/sub_issues" --paginate --jq '.[] | {number, state, labels: [.labels[].name]}' | jq -s .) \
  || finish blocked "構想 Issue #$parent の sub-issue の取得に失敗した"

nodes=()
for n in $(jq -r '.[] | select(.state == "open") | .number' <<< "$tasks" | sort -n); do
  jq -e --argjson n "$n" '.[] | select(.number == $n) | .labels | index("farm:status:in-review")' <<< "$tasks" > /dev/null \
    || finish skip "タスク #$n は in-review ではないため、PR が揃っていない"
  pr=$("$dir/open-prs.sh" "$n" | jq -r '.[0].number // empty')
  [ -n "$pr" ] || finish skip "タスク #$n の open な PR が無いため、PR が揃っていない"
  nodes+=("$(gh api "repos/{owner}/{repo}/pulls/$pr" --jq "{issue: $n, pr: .number, branch: .head.ref, base: .base.ref, draft}")")
done
nodes=$(printf '%s\n' "${nodes[@]}" | jq -s 'unique_by(.pr)')

[ "$(jq length <<< "$nodes")" -ge 2 ] || finish skip "Stack の対象の PR が2件未満"

edges='[]'
for n in $(jq -r '.[].issue' <<< "$nodes"); do
  blockers=$(gh api "repos/{owner}/{repo}/issues/$n/dependencies/blocked_by" --paginate --jq ".[] | select(.repository_url | endswith(\"/$repo\")) | .number") \
    || finish blocked "タスク #$n の依存の取得に失敗した"
  edges=$(jq -n --argjson e "$edges" --argjson n "$n" --arg b "$blockers" '$e + [$b | split("\n")[] | select(. != "") | {from: tonumber, to: $n}]')
done

# 依存先が必ず下に来るように並べ、決まらないものは Issue 番号の昇順にする（Kahn 法）。
ordered=$(jq -n --argjson nodes "$nodes" --argjson edges "$edges" '
  ($nodes | map(.issue)) as $ids
  | [$edges[] | select(.from as $f | .to as $t | ($ids | index($f)) and ($ids | index($t)))] as $e
  | reduce range(0; $ids | length) as $_ ({done: [], stuck: false};
      if .stuck then . else
        . as $s
        | ([$ids[] | select(. as $i | ($s.done | index($i) | not)
            and ([$e[] | select(.to == $i) | .from as $f | select($s.done | index($f) | not)] | length == 0))] | sort | first) as $next
        | if $next == null then .stuck = true else .done += [$next] end
      end)
  | if .stuck then null else .done end')
[ "$ordered" != null ] || finish blocked "構想内の依存が循環していて、順番を決められない"
stack=$(jq -n --argjson nodes "$nodes" --argjson ordered "$ordered" '[$ordered[] as $i | $nodes[] | select(.issue == $i) | {issue, pr, branch, base}]')

stacks='[]'
for pr in $(jq -r '.[].pr' <<< "$stack"); do
  if ! found=$(gh api "repos/{owner}/{repo}/stacks?pull_request=$pr" 2>&1); then
    grep -q "HTTP 404" <<< "$found" && finish blocked "このリポジトリでは Stacked PRs が使えない（API が 404）"
    finish blocked "Stack の取得に失敗した（PR #$pr）: $found"
  fi
  stacks=$(jq -n --argjson a "$stacks" --argjson f "$found" '$a + $f')
done
stacks=$(jq 'unique_by(.number // .id)' <<< "$stacks")

case $(jq length <<< "$stacks") in
  0)
    jq -n --argjson stack "$stack" '{status: "create", reason: "", stack: $stack}'
    ;;
  1)
    members=$(jq -c '[.[0].pull_requests[] | (.number // .pull_request_number // .)]' <<< "$stacks")
    order=$(jq -c '[.[].pr]' <<< "$stack")
    if [ "$members" = "$order" ]; then
      finish skip "同じ構成の Stack が作成済み"
    fi
    if jq -e -n --argjson m "$members" --argjson o "$order" '$o[0:($m | length)] == $m and ($m | length) < ($o | length)' > /dev/null; then
      jq -n --argjson stack "$stack" --argjson stacks "$stacks" --argjson m "$members" '
        {status: "append", reason: "", stack: $stack, stackNumber: ($stacks[0].number // $stacks[0].id), add: [$stack[].pr | select(. as $p | $m | index($p) | not)]}'
    else
      finish blocked "既存の Stack（PR: $members）の一番上に、順番を変えずに足せない（期待する順番: $order）"
    fi
    ;;
  *)
    finish blocked "対象の PR が複数の Stack に分かれている"
    ;;
esac
