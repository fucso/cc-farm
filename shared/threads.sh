#!/usr/bin/env bash
# 対応対象のレビュースレッドを JSON で出力する。
# 対象: 未解決で、最後のコメントが farm:mend の返信ではないスレッド。
# GraphQL が 403 の場合は、クラウドセッション専用のルートで取得する。
# 使い方: threads.sh <pr>
set -euo pipefail
pr=$1
dir=$(dirname "$0")

target='
  [.[] | select(.resolved | not)
   | select((.comments | last | .body) | contains("<!-- farm:mend:") | not)
   | {commentId: .comments[0].id, path, line, comments: [.comments[] | {author, body}]}]'

if [ "${2:-}" = "--rest" ]; then
  threads=$(gh api "repos/{owner}/{repo}/pulls/$pr/ccr/review_threads")
  comments=$(gh api "repos/{owner}/{repo}/pulls/$pr/comments" --paginate --jq '.[]' | jq -s .)
  jq -n --argjson threads "$threads" --argjson comments "$comments" '
    ($comments | map({key: (.id | tostring), value: {id, author: .user.login, body}}) | from_entries) as $byId
    | [$threads[] | {resolved, path, line, comments: [.comment_ids[] | $byId[tostring]]}]'
  exit 0
fi

"$dir/graphql-fallback.sh" "'$0' '$pr' --rest" \
  gh api graphql -F owner='{owner}' -F name='{repo}' -F pr="$pr" -f query='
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
   | {resolved: .isResolved, path, line,
      comments: [.comments.nodes[] | {id: .databaseId, author: .author.login, body}]}]' \
  | jq "$target"
