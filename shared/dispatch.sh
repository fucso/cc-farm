#!/usr/bin/env bash
# 疑似端末を割り当てて claude --cloud を実行し、作成されたセッションの URL を標準出力に返す。
# 使い方: dispatch.sh <prompt>
# 失敗（タイムアウトまたは作成失敗）の場合は、原因と claude の出力の末尾を標準エラーに出して、終了コード 1 で終わる。
set -uo pipefail
prompt=${1:?prompt が必要}
timeout_seconds=${DISPATCH_TIMEOUT_SECONDS:-120}
marker='https://claude\.ai/code/session_[A-Za-z0-9_]+'

output=$(mktemp)
trap 'rm -f "$output"' EXIT

PROMPT=$prompt script -qec 'exec claude --cloud "$PROMPT"' /dev/null >"$output" 2>&1 &
pid=$!

url=
reason=
deadline=$(( $(date +%s) + timeout_seconds ))
while :; do
  url=$(grep -aoE "$marker" "$output" | head -n1 || true)
  [ -n "$url" ] && break
  if ! kill -0 "$pid" 2>/dev/null; then
    reason="セッションを作成する前に claude --cloud が終了した"
    break
  fi
  if [ "$(date +%s)" -ge "$deadline" ]; then
    reason="${timeout_seconds} 秒以内にセッションの作成を確認できなかった"
    break
  fi
  sleep 1
done

pkill -P "$pid" 2>/dev/null || true
kill "$pid" 2>/dev/null || true
wait "$pid" 2>/dev/null || true

if [ -z "$url" ]; then
  {
    echo "dispatch 失敗: $reason"
    echo "--- claude の出力（末尾 20 行）---"
    tail -n 20 "$output" | sed 's/\x1b\[[0-9;?]*[a-zA-Z]//g' | tr -d '\r'
  } >&2
  exit 1
fi

echo "$url"
