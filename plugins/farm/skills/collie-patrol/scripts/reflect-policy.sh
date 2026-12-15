#!/usr/bin/env bash
# 方針提案コメントの「方針」節を、Issue 本文の要件・完了条件・範囲外・未確定事項に展開した新しい本文を出力する。
# 使い方: reflect-policy.sh <body-file> <proposal-file>
set -euo pipefail
body_file=$1
proposal_file=$2
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# 提案の ### <見出し> の節の本文を出力する。
h3() {
  awk -v t="$1" '
    /^##+ / { on = ($0 == "### " t); next }
    on { print }
  ' "$proposal_file"
}

# 「方針」節の「- <項目>:」の中身を、1段浅い箇条書きにして出力する。
item() {
  h3 方針 | awk -v label="$1" '
    $0 ~ "^- " label ":" {
      on = 1
      rest = $0
      sub("^- " label ":[ \t]*", "", rest)
      if (rest != "") print "- " rest
      next
    }
    /^- / { on = 0 }
    on { sub(/^  /, ""); print }
  '
}

item 要件 | sed "/^[[:space:]]*$/d" > "$tmp/要件"
item 完了条件 | sed "/^[[:space:]]*$/d" > "$tmp/完了条件"
item 範囲外 | sed "/^[[:space:]]*$/d" > "$tmp/範囲外"
h3 "残る未確定とリスク" | sed '/^[[:space:]]*$/d' > "$tmp/未確定事項"
if [ "$(tr -d '[:space:]-' < "$tmp/未確定事項")" = "なし" ]; then
  echo "-" > "$tmp/未確定事項"
fi

for section in 要件 完了条件 範囲外 未確定事項; do
  [ -s "$tmp/$section" ] || { echo "提案に「$section」に展開できる内容がない" >&2; exit 1; }
done

current=$body_file
for section in 要件 完了条件 範囲外 未確定事項; do
  awk -v t="$section" -v f="$tmp/$section" '
    /^## / {
      if (skip) skip = 0
      if ($0 == "## " t) {
        print
        print ""
        while ((getline line < f) > 0) print line
        print ""
        skip = 1
        replaced = 1
        next
      }
    }
    !skip { print }
    END {
      if (!replaced) {
        print ""
        print "## " t
        print ""
        while ((getline line < f) > 0) print line
      }
    }
  ' "$current" > "$tmp/out-$section"
  current=$tmp/out-$section
done
cat "$current"
