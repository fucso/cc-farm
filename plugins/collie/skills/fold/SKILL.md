---
name: fold
description: 既存の GitHub Issue を farm の管理下に取り込む。farm 外で起票された Issue にラベルを付けたい、または farm 用に作り直したいときに使う（例: "/collie:fold 3 5 8"、"既存の Issue を farm に取り込んで"）。
argument-hint: "<issue番号>..."
---

# fold

- 対象の Issue ごとに提案を提示し、shepherd の回答に従って、ラベル付けと Issue の作り直しを行うスキル。

## 引数

- issue 番号のリスト（必須）: 取り込む Issue。空白区切りの数字で受け取る。
- 引数は $ARGUMENTS で受け取る。無い場合は、他のことをする前にまず聞く。

## 前提

- commons プラグインがインストールされていて、/commons:issue-design と /commons:common-sense が使えること。
- gh と jq が利用可能で、認証済みであること。

## 手順

1. 規約の把握
   - /commons:issue-design と /commons:common-sense を呼び出す。
2. 提案の作成
   - 次のスクリプトで、対象の Issue の材料を取得する。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/propose.sh <issue>...
     ```

   - Issue ごとに、次を決める。
     - 詳細度: issue-design の基準（criteria.json）で判定する。
     - ステータス: common-sense の fold の規則に従う。
     - 作り直すかどうか: 作り直す場合は、新しい本文を issue-design のテンプレートに沿って書く。
3. 提示と回答
   - 全 Issue の提案を、1つの一覧にして提示する。
     - 列は、Issue、詳細度、ステータス、作り直し、紐付いている open な PR。
   - shepherd から、一括で回答を受ける。
   - 修正の指示があれば、提案を直して再度提示する。
4. 適用
   - 回答に従い、Issue ごとに次のスクリプトを実行する。
   - 作り直さない場合:

     ```
     ${CLAUDE_SKILL_DIR}/scripts/label.sh <issue> <idea|draft|ready> <ready|in-review|none>
     ```

   - 作り直す場合は、新しい本文をファイルに書き、次を実行する。新しい Issue の番号が出力される。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/rebuild.sh <issue> <title> <body-file> <idea|draft|ready> <ready|in-review|none>
     ```

5. 報告
   - Issue ごとに、付けたラベルと、作り直した場合は新しい Issue の番号を報告する。

## フロー

```mermaid
flowchart TD
    A[issue 番号のリスト] --> B[提案の作成]
    B --> C[一覧の提示と一括回答]
    C --> D{作り直すか}
    D -->|作り直さない| E[ラベル付け]
    D -->|作り直す| F[起票・元の Issue を closed・PR に Closes を追記]
    E --> G[報告]
    F --> G
```
