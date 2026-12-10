#!/usr/bin/env bash
# Issue と、その open な依存先の Issue・PR の内容を JSON にまとめて出力する。
# 依存先は dependency-prs.sh が決める。
# 使い方: context.sh <issue>
# 出力: {"issue":{number,title,body},"dependencies":[{"issue":{number,title,body},"pr":{number,branch,title,body}}]}
set -euo pipefail
issue=$1
dir=$(dirname "$0")
brief='{number, title, body: (.body // "")}'
jq -n \
  --argjson issue "$(gh api "repos/{owner}/{repo}/issues/$issue" --jq "$brief")" \
  --argjson dependencies "$(
    "$dir/dependency-prs.sh" "$issue" | jq -c '.[]' | while IFS= read -r dep; do
      n=$(jq -r .issue <<< "$dep")
      p=$(jq -r .pr <<< "$dep")
      jq -n \
        --argjson issue "$(gh api "repos/{owner}/{repo}/issues/$n" --jq "$brief")" \
        --argjson pr "$(gh api "repos/{owner}/{repo}/pulls/$p" --jq "{number, branch: .head.ref, title, body: (.body // \"\")}")" \
        '{issue: $issue, pr: $pr}'
    done | jq -s .
  )" \
  '{issue: $issue, dependencies: $dependencies}'
