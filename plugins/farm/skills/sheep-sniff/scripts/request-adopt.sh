#!/usr/bin/env bash
# Issue を提案済みに戻し、最新の方針提案の採用を dispatch して、セッションの URL を JSON で出力する。
# 使い方: request-adopt.sh <issue>
set -euo pipefail
dir=$(dirname "$0")
issue=$1
"$dir/swap-label.sh" "$issue" status proposed
url=$("$dir/dispatch.sh" "/farm:sheep-adopt $issue")
jq -n --arg url "$url" '{url: $url}'
