#!/usr/bin/env bash
# 提案済み（proposed）の open な Issue を、次の処理ごとに仕分けして JSON で出力する。
#   - 最新コメントが farm のコメントではない: 調査し直す（構想 Issue は survey、それ以外は sniff）
#   - 最新の提案コメントに shepherd の +1 リアクションがあり、最新の提案が方針提案で、残る未確定がない構想でない Issue: 採用（adopt）
# 出力: {"sniff":[Issue番号],"survey":[Issue番号],"adopt":[Issue番号]}
# 使い方: classify-proposed.sh
set -euo pipefail
repo=$(gh api repos/{owner}/{repo} --jq .full_name)
shepherd=$(gh api "repos/$repo" --jq .owner.login)

sniff=()
survey=()
adopt=()

for row in $(gh api "repos/$repo/issues?state=open&labels=farm:status:proposed" --paginate \
  --jq '.[] | select(has("pull_request") | not) | select([.labels[].name] | index("farm:detail:ready") | not) | "\(.number):\([.labels[].name] | index("farm:kind:concept") != null)"'); do
  issue=${row%%:*}
  concept=${row##*:}
  comments=$(gh api "repos/$repo/issues/$issue/comments" --paginate --jq '.[] | {id, body}' | jq -s .)
  if jq -e 'last // empty | .body | startswith("<!-- farm:") | not' <<<"$comments" > /dev/null; then
    if [ "$concept" = true ]; then survey+=("$issue"); else sniff+=("$issue"); fi
    continue
  fi
  [ "$concept" = false ] || continue
  proposal=$(jq -c '[.[] | select(.body | test("^<!-- farm:sheep-sniff:proposal -->"))] | last // empty' <<<"$comments")
  [ -n "$proposal" ] || continue
  jq -e '.body | contains("ゴール種別: 方針提案")' <<<"$proposal" > /dev/null || continue
  jq -e '.body | split("### 残る未確定とリスク")[1] // "" | gsub("[\\s-]"; "") | . == "なし"' <<<"$proposal" > /dev/null || continue
  id=$(jq -r .id <<<"$proposal")
  if gh api "repos/$repo/issues/comments/$id/reactions" --paginate \
    --jq "[.[] | select(.content == \"+1\" and .user.login == \"$shepherd\")] | length" | grep -qv '^0$'; then
    adopt+=("$issue")
  fi
done

join() { local IFS=,; echo "[$*]"; }
jq -n --argjson sniff "$(join "${sniff[@]}")" --argjson survey "$(join "${survey[@]}")" --argjson adopt "$(join "${adopt[@]}")" \
  '{sniff: $sniff, survey: $survey, adopt: $adopt}'
