#!/usr/bin/env bash
# shared/ のスクリプトを、destinations.json が定める各プラグインの scripts/ にコピーする。
# --check: コピーせず、正本と一致しているかだけを確認する。ずれがあれば失敗する。
# 使い方: shared/sync.sh [--check]
set -euo pipefail
cd "$(dirname "$0")/.."
check=false
[ "${1:-}" = "--check" ] && check=true
status=0
while IFS=$'\t' read -r name dir; do
  src="shared/$name"
  dest="$dir/$name"
  if $check; then
    if ! cmp -s "$src" "$dest"; then
      echo "正本と一致しない: $dest" >&2
      status=1
    fi
  else
    cp -p "$src" "$dest"
  fi
done < <(jq -r 'to_entries[] | .key as $n | .value[] | [$n, .] | @tsv' shared/destinations.json)
exit $status
