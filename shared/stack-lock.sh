#!/usr/bin/env bash
# 計画の対象の Issue を、取り込みの間だけ in-progress にし、終わったら in-review に戻す。
# unlock の --except は、人間の判断待ちにした Issue で、ラベルに触れない。
# lock は、対象のどれかが in-review でなければ（ほかの実行が取り込み中など）、何も変えずに終了コード 10 で終了する。
# 使い方: stack-lock.sh lock|unlock <plan-file> [--except <issue>]
set -euo pipefail
action=$1
plan=$2
except=${4:-}
dir=$(dirname "$0")
case $action in
  lock) to=in-progress ;;
  unlock) to=in-review ;;
esac
if [ "$action" = lock ]; then
  for n in $(jq -r '.stack[].issue' "$plan"); do
    gh api "repos/{owner}/{repo}/issues/$n/labels" --jq '.[].name' | grep -qx 'farm:status:in-review' || exit 10
  done
fi
for n in $(jq -r '.stack[].issue' "$plan"); do
  [ "$n" = "$except" ] || "$dir/swap-label.sh" "$n" status "$to"
done
