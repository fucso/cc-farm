---
name: fold
description: 既存の GitHub Issue を1件、farm の管理下に取り込む。farm 外で起票された Issue にラベルを付けたい、または farm 用に作り直したいときに使う（例: "/collie:fold 3"、"Issue #3 を farm に取り込んで"）。
argument-hint: "<issue番号>"
---

# fold

- 1件の Issue を分析し、ユーザーの確認に従って、ラベル付け、作り直し、または取り込まない、のいずれかを行うスキル。

## 引数

- issue（必須）: 取り込む Issue の番号。
- 引数は $ARGUMENTS で受け取る。無い場合は、他のことをする前にまず聞く。

## 前提

- commons プラグインがインストールされていて、/commons:issue-design と /commons:common-sense が使えること。
- gh と jq が利用可能で、認証済みであること。

## 手順

1. 規約の把握
   - /commons:issue-design と /commons:common-sense を呼び出す。
2. 分析
   - 次のスクリプトで、対象の Issue の材料を取得する。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/propose.sh <issue>

     return { number, title, body, type, labels, isPullRequest, openPrs: [{ number, title }] }
     ```

   - 次を決める。
     - 要件の充足: Issue が必要とする要件を、farm が扱える形で満たしているかを issue-design の基準で確認する。
       - 満たしていない場合は、どこが不足または不正かを特定する。
       - 作り直しをユーザーにサジェストする。
     - 詳細度: issue-design の基準（criteria.json）で判定する。
     - ステータス: common-sense の fold の規則に従う。
     - 作り直すかどうか: 作り直す場合は、新しい本文を issue-design のテンプレートに沿って書く。
3. 確認
   - 提案を提示する。
     - 項目は、要件の充足（不足・不正があれば、その箇所の説明と作り直しの提案）、詳細度、ステータス、作り直すかどうか、紐付いている open な PR。
   - ユーザーから回答を受ける。回答は、提案どおりに適用する、修正して適用する、取り込まない、のいずれか。
   - 修正の指示があれば、提案を直して再度提示する。
4. 適用
   - 取り込まない場合は、何も変更せずに手順 5 に進む。
   - 作り直さない場合:

     ```
     ${CLAUDE_SKILL_DIR}/scripts/label.sh <issue> <idea|draft|ready> <ready|in-review|none>
     ```

   - 作り直す場合は、新しい本文をファイルに書き、次を実行する。新しい Issue の番号が出力される。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/rebuild.sh <issue> <title> <body-file> <idea|draft|ready> <ready|in-review|none>
     ```

5. 報告
   - 付けたラベルと、作り直した場合は新しい Issue の番号を報告する。取り込まなかった場合は、その旨を報告する。

## フロー

```mermaid
flowchart TD
    A[issue 番号] --> B[分析]
    B --> C[提案の提示と確認]
    C --> D{回答}
    D -->|取り込まない| G[報告]
    D -->|作り直さない| E[ラベル付け]
    D -->|作り直す| F[起票・元の Issue を closed・PR に Closes を追記]
    E --> G
    F --> G
```
