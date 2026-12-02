---
name: muster
description: エージェントと対話して GitHub Issue を起票・更新する。新しい Issue を起こしたいとき、または既存の Issue の続きを考えたいときに使う（例: "/collie:muster 通知機能を追加したい"、"/collie:muster 12"）。ゴールの詳細度は固定せず、アイディアのまま終わってよい。最後に詳細度を評価してラベルを付け替える。
argument-hint: "[テーマまたはissue番号]"
---

# muster

- 対話を通じて、Issue を起票する、または既存の Issue を更新するスキル。
- 対話の型は pstack の sharpen をベースにする。

## 引数

- テーマ: 新規起票のお題。自由文で受け取る。
- issue 番号: 既存の Issue の続きを考える。数字のみ、または Issue の URL で受け取る。
- 引数は $ARGUMENTS で受け取る。無い場合は、他のことをする前にまず聞く。

## 前提

- commons プラグインがインストールされていて、/commons:issue-design が使えること。
- pstack プラグイン（michael-denyer/pstack-claude）がインストールされていること。
- gh が利用可能で、認証済みであること。

## 手順

1. 規約の把握
   - /commons:issue-design を呼び出す。
   - 参照する規約は issue-design のみとする。
2. 入力の把握
   - issue 番号の場合は、次のコマンドで Issue を取得し、現状の内容を把握する。

     ```
     gh issue view <issue>
     ```

   - テーマの場合は、テーマの内容を把握する。
3. ディスカッション
   - /pstack:sharpen の型で、ユーザーと対話してテーマや Issue を深める。
   - ディスカッション中に生じた疑問や障害は、pstack のスキルをエージェント自身が選んで呼び出して解決する。ユーザーにスキル名を言わせない。
   - ゴールの詳細度は固定しない。アイディアレベルで終わってよい。
4. Issue への反映
   - 新規の場合は、テンプレートに沿った本文をファイルに書き、次のスクリプトで起票する。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/create.sh <title> <body-file> <type>
     ```

   - 既存の Issue の場合は、次のコマンドで本文を更新する。

     ```
     gh issue edit <issue> --body-file <body-file>
     ```

   - 既存の Issue を編集した場合は、変更履歴を書いたファイルを用意し、次のスクリプトでコメントに残す。初回起票時はコメントしない。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/comment-update.sh <issue> <body-file>
     ```

5. 詳細度チェック
   - issue-design の詳細度評価に従って、Issue の詳細度を判定する。
   - 次のスクリプトで、farm:detail: ラベルを付け替える。ready の場合は farm:status:ready も付く。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/set-detail.sh <issue> <idea|draft|ready>
     ```

## フロー

```mermaid
flowchart TD
    A[引数] --> B{テーマか issue 番号か}
    B -->|テーマ| C[ディスカッション]
    B -->|issue 番号| D[Issue を取得] --> C
    C --> E{新規か既存か}
    E -->|新規| F[起票]
    E -->|既存| G[本文更新と変更履歴コメント]
    F --> H[詳細度チェック]
    G --> H
```
