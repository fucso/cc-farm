#!/usr/bin/env bash
# Issue を Closes などで参照する open なプルリクエストを、JSON 配列で出力する。
# 使い方: open-prs.sh <issue>
set -euo pipefail
issue=$1
gh api 'repos/{owner}/{repo}/pulls?state=open&per_page=100' --paginate --jq '.[] | {number, title, body: (.body // "")}' \
  | jq -s --arg issue "$issue" '[.[] | select(.body | test("(close[sd]?|fix(e[sd]?)?|resolve[sd]?)\\s*:?\\s*#" + $issue + "\\b"; "i")) | {number, title}]'
