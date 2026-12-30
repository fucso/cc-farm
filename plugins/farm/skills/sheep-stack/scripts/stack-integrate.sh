#!/usr/bin/env bash
# 一番下の PR の base と、下から順の各 PR のブランチを、1つ下のブランチへ向けてローカルで merge する。push はしない。
# コンフリクトした場合は、merge を途中の状態で残し、終了コード 11 で終了する。解消してコミットし、再実行する。
# コンフリクト以外の merge の失敗は、終了コード 1 で終了する。
# 取り込み済みのブランチは飛ばすため、何度実行しても同じ結果になる。作業ツリーはクリーンであること。
# --abort <戻り先ブランチ>: 進行中の merge を中止し、戻り先を origin の状態に戻して、計画のほかのローカルブランチを削除する。
# 出力: {"status":"merged","changed":[取り込みで更新したブランチ]} または {"status":"conflict","branch":"...","issue":N,"files":[...]}
# 使い方: stack-integrate.sh <plan-file> [--abort <戻り先ブランチ>]
set -euo pipefail
plan=$1
mapfile -t branches < <(jq -r '.stack[].branch' "$plan")
mapfile -t issues < <(jq -r '.stack[].issue' "$plan")
bottom_base=$(jq -r '.stack[0].base' "$plan")

if [ "${2:-}" = "--abort" ]; then
  git merge --abort 2>/dev/null || true
  git checkout -q "$3"
  git reset -q --hard "origin/$3"
  for b in "${branches[@]}"; do
    [ "$b" = "$3" ] || git branch -D "$b" > /dev/null 2>&1 || true
  done
  exit 0
fi

if [ "$(git rev-parse --is-shallow-repository)" = true ]; then
  git fetch -q --unshallow origin >&2
fi
for b in "$bottom_base" "${branches[@]}"; do
  git fetch -q origin "+refs/heads/$b:refs/remotes/origin/$b" >&2
done
git checkout -q --detach >&2
for b in "${branches[@]}"; do
  if git show-ref --verify --quiet "refs/heads/$b" && git merge-base --is-ancestor "origin/$b" "$b"; then
    continue
  fi
  git branch -f "$b" "origin/$b" > /dev/null
done

# 下から順に、ブランチ i へ「ブランチ i-1（一番下は base）」を取り込む。
changed=()
for i in "${!branches[@]}"; do
  b=${branches[$i]}
  if [ "$i" -eq 0 ]; then below="origin/$bottom_base"; else below=${branches[$((i - 1))]}; fi
  if ! git merge-base --is-ancestor "$below" "$b"; then
    git checkout -q "$b" >&2
    if ! git merge --no-edit "$below" >&2; then
      files=$(git diff --name-only --diff-filter=U | jq -R . | jq -s .)
      if [ "$(jq length <<< "$files")" -eq 0 ]; then
        git merge --abort 2>/dev/null || true
        echo "$b への $below の merge が、コンフリクト以外の理由で失敗した" >&2
        exit 1
      fi
      jq -n --arg branch "$b" --argjson issue "${issues[$i]}" --argjson files "$files" '{status: "conflict", branch: $branch, issue: $issue, files: $files}'
      exit 11
    fi
  fi
  if ! git merge-base --is-ancestor "$b" "origin/$b"; then
    changed+=("$b")
  fi
done
printf '%s\n' "${changed[@]:-}" | jq -R . | jq -s '{status: "merged", changed: map(select(. != ""))}'
