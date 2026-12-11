#!/usr/bin/env bash
# Issue に紐づく open なプルリクエストを、JSON 配列で出力する。
# 先に development（Issue に紐づく PR）で探し、無ければ本文の Closes などのキーワードで探す。
# GraphQL が 403 の場合は、本文のキーワードだけで探す。
# 使い方: open-prs.sh <issue>
set -euo pipefail
issue=$1
dir=$(dirname "$0")
repo=$(gh api repos/{owner}/{repo} --jq .full_name)
linked=$("$dir/graphql-fallback.sh" "echo '[]'" gh api graphql -F owner="${repo%/*}" -F name="${repo#*/}" -F issue="$issue" -f query='
query($owner: String!, $name: String!, $issue: Int!) {
  repository(owner: $owner, name: $name) {
    issue(number: $issue) {
      closedByPullRequestsReferences(first: 100) { nodes { number title state } }
    }
  }
}' --jq '[.data.repository.issue.closedByPullRequestsReferences.nodes[] | select(.state == "OPEN") | {number, title}]')
if [ "$(jq length <<< "$linked")" -gt 0 ]; then
  echo "$linked"
  exit 0
fi
gh api 'repos/{owner}/{repo}/pulls?state=open&per_page=100' --paginate --jq '.[] | {number, title, body: (.body // "")}' \
  | jq -s --arg issue "$issue" '[.[] | select(.body | test("(close[sd]?|fix(e[sd]?)?|resolve[sd]?)\\s*:?\\s*#" + $issue + "\\b"; "i")) | {number, title}]'
