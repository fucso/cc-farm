---
name: sheep-adopt
description: 提案済みの Issue の最新の方針提案を採用し、Issue 本文に反映して ready にする。方針提案の採用を頼まれたときに使う（例: "/farm:sheep-adopt 12"、"issue #12 の提案を採用して"）。調査と提案はしない。
argument-hint: "[issue番号またはURL]"
---

# adopt

- 提案済みの Issue 1件の最新の方針提案を採用し、本文に反映して ready にするスキル。

## 引数

- issue（必須）: 現在のリポジトリの Issue 番号または URL。$ARGUMENTS で受け取る。
- issue が無い、または不正な場合は、聞かずに終了する。

## 手順

1. 規約の把握
   - /farm:common-sense を呼び出し、farm の規約と状態の流れを把握する。
   - /farm:issue-design を呼び出し、Issue 形式と ready の条件を把握する。
2. 着手
   - 次のスクリプトを実行する。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/start.sh <issue>

     return { issue: { number, title, body }, proposal: { id, body } }
     ```

   - 終了コードが 10 の場合は、対象外なので、状態を変えずに終了する。
   - 終了コードが 0 の場合は、手順 3 に進む。
3. 本文の作成
   - proposal の「方針」節を、issue の本文の要件・完了条件・範囲外に展開した新しい本文を作成し、ファイルに保存する。
   - 未確定事項は、proposal の「残る未確定とリスク」から、残る未確定だけを移す。
   - 目的と背景・文脈は、方針と食い違う部分だけを直す。
   - 変更履歴（反映した提案コメントの ID と、変えた節）を、別のファイルに保存する。
4. 終わり方
   - 次のスクリプトを実行する。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/finish.sh <issue> <body-file> <history-file>
     ```

## ガードレール

- 対象の Issue の範囲だけで作業する。
- 提案の内容を変更しない。
