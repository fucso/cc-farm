#!/usr/bin/env bash
# farm のラベルが無い open な Issue（プルリクエストを除く）の番号を JSON 配列で出力する。
# 出力: [Issue番号]
# 使い方: unmanaged.sh
set -euo pipefail
gh api 'repos/{owner}/{repo}/issues?state=open&per_page=100' --paginate \
  --jq '.[] | select(.pull_request == null and (any(.labels[]; .name | startswith("farm:")) | not)) | .number' | jq -s .
