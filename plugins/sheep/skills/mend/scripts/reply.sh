#!/usr/bin/env bash
# レビュースレッドに種別マーカー付きで返信する。スレッドは resolve しない。
# 使い方: reply.sh <pr> <commentId> <fixed|not-fixed|question> <本文>
set -euo pipefail
pr=$1
comment=$2
kind=$3
body=$4
case "$kind" in
  fixed | not-fixed | question) ;;
  *) echo "kind は fixed / not-fixed / question のいずれか: $kind" >&2; exit 1 ;;
esac
repo=$(gh repo view --json nameWithOwner --jq .nameWithOwner)
gh api -X POST "repos/$repo/pulls/$pr/comments/$comment/replies" \
  -f body="<!-- farm:mend:$kind -->"$'\n'"$body"
