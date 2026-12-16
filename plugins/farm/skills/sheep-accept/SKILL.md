---
name: sheep-accept
description: 提案済みの Issue の最新の方針提案を、Issue 本文に反映して ready にする。方針提案の ready 化を頼まれたときに使う（例: "/farm:sheep-accept 12"、"issue #12 の提案を ready にして"）。調査と提案はしない。
argument-hint: "[issue番号またはURL]"
---

# accept

- 提案済みの Issue 1件の最新の方針提案を、本文に反映して ready にするスキル。

## 引数

- issue（必須）: 現在のリポジトリの Issue 番号または URL。$ARGUMENTS で受け取る。
- issue が無い、または不正な場合は、聞かずに終了する。

## 手順

1. 規約の把握
   - /farm:common-sense を呼び出し、farm の規約と状態の流れを把握する。
2. 反映
   - 次のスクリプトを実行する。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/accept.sh <issue>

     return { issue: Issue 番号, comment: 反映した提案コメントの ID }
     ```

   - 終了コードが 10 の場合は、対象外なので、状態を変えずに終了する。
   - 終了コードが 0 の場合は、反映済みなので終了する。

## ガードレール

- 対象の Issue の範囲だけで作業する。
- 提案の内容を変更しない。
