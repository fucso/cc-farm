---
name: sheep-sniff
description: 実装に着手できないレベルの Issue（idea / draft）を調査し、対応内容の提案を Issue コメントに残す。Issue の調査と提案を頼まれたときに使う（例: "/farm:sheep-sniff 12"、"issue #12 を調査して提案して"）。実装と Issue 本文の書き換えはしない。
argument-hint: "[issue番号またはURL]"
---

# sniff

- GitHub Issue を1件調査し、結果を提案コメントとして残すスキル。
- 到達可能な一番上のゴールを狙い、終了時に Issue を提案済みにする。

## 引数

- issue（必須）: 現在のリポジトリの Issue 番号または URL。$ARGUMENTS で受け取る。
- issue が無い、または不正な場合は、聞かずに終了する。

## 手順

1. 規約の把握
   - /farm:common-sense を呼び出し、farm の規約と状態の流れを把握する。
2. Issue の確認
   - 次のスクリプトで、Issue 本文と全コメントを取得する。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/read-issue.sh <issue>

     return { issue: { number, title, body, state, labels }, comments: [{ author, created_at, body }] }
     ```

   - Issue が open でない場合は、状態を変えずに終了する。
3. 着手
   - 次のスクリプトで、ステータスを investigating に付け替える。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/swap-label.sh <issue> status investigating
     ```

4. 調査範囲の決定
   - コメントにユーザーの指示があれば、それを優先する。
   - 過去の sheep-sniff の提案と collie-muster の履歴コメントも範囲に含め、同じ調査を繰り返さない。
   - Issue に記載の単一の目的を見つける。
     - 目的が1つに絞れない場合は、Issue の分割も提案する。
     - その場合は、主たる目的、または先に達成すべき目的を、今回の調査の対象にする。
   - 目的に対して、現状の Issue の情報と実装状況で足りない部分をリストする。
   - 範囲は、リストした不足を埋めるために必要な確認と、ゴールの判定に必要な確認に限る。
   - 目的の再定義や範囲の拡大はしない。
5. 調査
   - リストした不足について、調査と設計検討を行う。
     - 実装方針が固まっていない場合は、既存の実装、リポジトリのルール、ネット上のデファクトスタンダードから、要件に対して最善の実装アプローチを提案する。この場合は policy になりうる。
     - 要件が固まっていない場合は、足りていない情報をリストし、ユーザーへの質問として整理する。
   - 設計や調査の要所では、pstack の設計系・調査系のスキルの利用を検討する。
6. ゴールの判定
   - 調査の結果から、到達できる一番上のゴールを選ぶ。
   - ゴールの定義は goals.json にある。

     ```mermaid
     flowchart TD
         A[調査の結果] --> B{目的と背景が確定し、未確定事項が事実で埋まり、判断の分岐が残らない}
         B -->|はい| C[policy]
         B -->|いいえ| D{事実は集められるが、選択肢や作業の広がりが残る}
         D -->|はい| E[report]
         D -->|いいえ| F[questions]
     ```

   - 「やらないほうがよい」という結論も、提案として出す。
   - 目的が1つに絞れず分割を提案する場合は、どの方針でどの部分を分割すべきかを、ゴールに加えて書く。policy、report のどちらとも重複できる。
7. 提案コメントの作成
   - 選んだゴールの template を goals.json から引き、本文をファイルに保存する。
   - ゴール種別と調査範囲を必ず明記する。
8. 終わり方
   - 次のスクリプトで、コメントの投稿と提案済みへの付け替えを行う。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/finish.sh <issue> <body-file>
     ```

   - 調査を続けられず、人間の判断が要る場合は、提案の代わりに次のスクリプトで止まって終了する。理由を書く。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/stop.sh sheep-sniff <issue> <理由>
     ```

## ガードレール

- 対象の Issue の範囲だけで作業する。
- Issue 本文を書き換えない。
- farm:detail: ラベルを変更しない。
- 実装しない。
