---
name: sheep-survey
description: 構想・マイルストーンの Issue（farm:kind:concept）の現状を把握し、未カバー部分のタスク分割案を提案コメントに残す。構想 Issue の調査と分割の提案を頼まれたときに使う（例: "/farm:sheep-survey 1"、"構想 issue #1 を survey して"）。起票、Issue 本文の書き換え、ready 化はしない。
argument-hint: "[構想issue番号またはURL]"
---

# survey

- 構想 Issue を1件調査し、カバレッジ対応表とタスク分割案を提案コメントとして残すスキル。
- 終了時に Issue を提案済みにする。

## 引数

- issue（必須）: 現在のリポジトリの構想 Issue の番号または URL。$ARGUMENTS で受け取る。
- issue が無い、または不正な場合は、聞かずに終了する。

## 手順

1. 規約の把握
   - /farm:common-sense を呼び出し、farm の規約と状態の流れを把握する。
   - 提案コメントのタスク分割案は、/farm:issue-design を呼び出して、Issue の規模の規約に従う。
2. Issue の確認
   - 次のスクリプトで、構想 Issue の本文と全コメントを取得する。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/read.sh <issue>

     return { issue: { number, title, body, state, labels }, comments: [{ author, created_at, body }] }
     ```

   - Issue が open でない、または farm:kind:concept でない場合は、状態を変えずに終了する。
3. 着手
   - 次のスクリプトを実行する。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/start.sh <issue>
     ```

4. 現状の収集
   - 構想 Issue の本文を、構想と決定事項の正本として読む。
   - 現在の実装（コード）を読む。
   - 次のスクリプトで、既存のタスク Issue（open / closed）とマージ済み PR を取得する。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/inventory.sh

     return { tasks: [{ number, title, state, state_reason, labels }], mergedPrs: [{ number, title, merged_at }] }
     ```

   - コメントのうち、過去の survey の提案は、同じ提案を繰り返さないために読む。
5. 現状の分類
   - 構想の各要素を、実装済み、タスク Issue で進行中、未カバーのいずれかに分類し、対応表にする。
   - 実装が構想からずれている箇所は、事実として示す。構想が古いのか実装が違うのかは判断せず、人間に返す。
6. タスク分割案
   - 未カバーの部分を、1 Issue = 1セッション = 1 PR の規模で分ける。
   - 依存関係と順序を示す。
   - 各タスクについて、タスク化に必要な情報を集める。
     - 事実で埋まるものは、調査して埋める。
     - 判断が要るものは、なぜ聞くか、可能なら選択肢と推奨を添えて質問にする。
7. 提案コメントの作成
   - templates/proposal.md に従って本文を作成し、ファイルに保存する。
   - 調査範囲を必ず明記する。
8. 終わり方
   - 次のスクリプトで、コメントの投稿と提案済みへの付け替えを行う。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/finish.sh <issue> <body-file>
     ```

   - 調査を続けられず、人間の判断が要る場合は、提案の代わりに次のスクリプトで止まって終了する。理由を書く。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/stop.sh sheep-survey <issue> <理由>
     ```

## ガードレール

- 対象の Issue の範囲だけで作業する。
- タスク Issue を起票しない。
- 構想 Issue の本文を書き換えない。
- 各タスクを ready にしない。
- 実装しない。
