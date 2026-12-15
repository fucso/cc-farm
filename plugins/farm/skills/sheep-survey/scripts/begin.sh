#!/usr/bin/env bash
# 構想 Issue の調査に着手する。対象の状態であれば、調査中への付け替えと、既存タスクの収集まで行う。
# Issue が open でない、または farm:kind:concept でない場合は、状態を変えずに終了コード 10 で終了する。
# 出力: 構想 Issue の本文と全コメント、既存のタスク Issue、マージ済み PR の JSON
# 使い方: begin.sh <issue>
set -euo pipefail
dir=$(dirname "$0")
issue=$1
read_result=$("$dir/read-issue.sh" "$issue")
if ! jq -e '.issue | .state == "open" and (.labels | index("farm:kind:concept"))' <<<"$read_result" > /dev/null; then
  exit 10
fi
"$dir/swap-label.sh" "$issue" status investigating
jq -n --argjson read "$read_result" --argjson inventory "$("$dir/inventory.sh")" '$read + $inventory'
