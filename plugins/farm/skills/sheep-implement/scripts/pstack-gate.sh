#!/usr/bin/env bash
# pstack のスキル呼び出しを記録し、必須のスキルが未実施の間は git commit と create-pr.sh を拒否する。
# フックの入力（JSON）を標準入力から受け取る。拒否する場合は、理由を標準エラーに出して終了コード 2 で終了する。
# 使い方: pstack-gate.sh record|check
set -euo pipefail
input=$(cat)
dir=${PSTACK_GATE_DIR:-${TMPDIR:-/tmp}/pstack-gate}/$(jq -r '.session_id // "none"' <<< "$input")
mkdir -p "$dir"
case $1 in
  record)
    skill=$(jq -r '.tool_input.skill // empty' <<< "$input")
    case $skill in
      pstack:deslop|pstack:no-comments|pstack:unslop) touch "$dir/${skill#pstack:}" ;;
    esac
    ;;
  check)
    cmd=$(jq -r '.tool_input.command // empty' <<< "$input")
    required=()
    if grep -qE '(^|[;&|]) *git( +-[cC] +[^ ;&|]+| +-[^ ;&|]+)* +commit( |$)' <<< "$cmd"; then required=(deslop); fi
    if grep -qE '(^|[;&|]) *(bash +)?[^ ;&|]*create-pr\.sh' <<< "$cmd"; then required=(deslop no-comments unslop); fi
    for r in "${required[@]}"; do
      if [ ! -e "$dir/$r" ]; then
        echo "pstack:$r が未実施のため拒否した" >&2
        exit 2
      fi
    done
    ;;
esac
