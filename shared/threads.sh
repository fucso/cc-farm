#!/usr/bin/env bash
# 対応対象のレビュースレッドを JSON で出力する。
# 対象: 未解決で、最後のコメントが farm:mend の返信ではないスレッド。
# 使い方: threads.sh <pr>
set -euo pipefail
pr=$1
repo=$(gh repo view --json nameWithOwner --jq .nameWithOwner)
gh api graphql -F owner="${repo%/*}" -F name="${repo#*/}" -F pr="$pr" -f query='
query($owner: String!, $name: String!, $pr: Int!) {
  repository(owner: $owner, name: $name) {
    pullRequest(number: $pr) {
      reviewThreads(first: 100) {
        nodes {
          isResolved
          path
          line
          comments(first: 100) { nodes { databaseId body author { login } } }
        }
      }
    }
  }
}' --jq '
  [.data.repository.pullRequest.reviewThreads.nodes[]
   | select(.isResolved | not)
   | select((.comments.nodes | last | .body) | contains("<!-- farm:mend:") | not)
   | {commentId: .comments.nodes[0].databaseId, path, line,
      comments: [.comments.nodes[] | {author: .author.login, body}]}]'
