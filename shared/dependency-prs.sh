#!/usr/bin/env bash
# Issue の open な依存先（blocked by）のうち、open な PR を持つものを、依存先の Issue 番号の昇順で JSON 配列にして出力する。
# 依存先の PR は、本文の Closes による紐付けで引く。
# 使い方: dependency-prs.sh <issue>   出力: [{"issue":N,"pr":N,"branch":"...","base":"..."}]
set -euo pipefail
issue=$1
blockers=$(gh api "repos/{owner}/{repo}/issues/$issue/dependencies/blocked_by" --paginate --jq '.[] | select(.state == "open") | .number' | jq -s .)
gh api "repos/{owner}/{repo}/pulls?state=open&per_page=100" --paginate --jq '.[] | {pr: .number, branch: .head.ref, base: .base.ref, body: (.body // "")}' \
  | jq -s --argjson blockers "$blockers" '[.[] as $p | $blockers[] as $n | select($p.body | test("Closes #\($n)\\b")) | {issue: $n, pr: $p.pr, branch: $p.branch, base: $p.base}] | sort_by(.issue)'
