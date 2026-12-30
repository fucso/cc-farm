---
name: sheep-mend
description: changes requested のレビューコメントに対応して、PR を修正する。レビューコメントへの対応を頼まれたときに使う（例: "/farm:sheep-mend 12"、"PR #12 のレビューに対応して"）。実装の進め方は pstack の poteto-mode に、自己レビューは interrogate に委譲する。マージはしない。
argument-hint: "[PR番号またはURL]"
---

# mend

- changes requested のレビューコメントに対応し、PR を更新するスキル。
- 実装から CI 監視までは /farm:sheep-implement に委譲する。

## 引数

- pr（必須）: 現在のリポジトリの PR 番号または URL。$ARGUMENTS で受け取る。
- pr が無い、または不正な場合は、聞かずに終了する。

## 手順

1. 規約の把握
   - /farm:common-sense を呼び出し、farm の規約と状態の流れを把握する。
2. 対象スレッドの取得
   - 次のスクリプトを実行する。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/threads.sh <pr>

     return [{ commentId, path, line, comments: [{ author, body }] }]（対応対象のスレッド）
     ```

   - 対象が無い場合は、何も変更せずに終了する。
3. 着手
   - 次のスクリプトを実行する。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/start.sh <pr>

     return { issue: Issue 番号, base: PRのマージ先, dependencies: [{ issue, pr, branch, base }]（open な依存先の PR） }
     ```

   - 終了コードが 10 の場合は、止まっているので、そこで終了する。
   - 終了コードが 0 の場合は、手順 4 に進む。
4. スコープ外スレッドの仕分け
   - 対象スレッドを、対象 Issue のスコープと照らして仕分ける。
   - スコープを明らかに逸脱しているスレッドは、手順 5 で新規 Issue にする。手順 6 の実装には含めない。
   - 逸脱の判断が曖昧なスレッドは、仕分けずに通常のスレッドとして扱い、手順 7 で question の返信にする。
5. スコープ外スレッドの起票
   - /farm:issue-design を呼び出し、Issue 形式と詳細度評価に従う。
   - スコープ外のスレッドごとに、本文をファイルに書き、次のスクリプトを実行する。
     - 本文の背景・文脈に、対象 PR の範囲外であること、元のスレッドの URL、逸脱ポイントを記録する。
     - コメントからわかる範囲だけを書く。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/create.sh <title> <body-file> <type>

     return { issue: 起票した Issue の番号 }
     ```

   - 詳細度を評価し、次のスクリプトを実行する。詳細が足りない場合は idea または draft にする。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/set-detail.sh <issue> <idea|draft|ready>
     ```

   - 対象スレッドがすべてスコープ外の場合は、手順 6 を飛ばして手順 7 に進む。
6. 実装
   - 次のスクリプトを実行する。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/context.sh <issue>

     return { issue: { number, title, body }, dependencies: [{ issue: { number, title, body }, pr: { number, branch, title, body } }] }
     ```

   - スコープ外を除いた対象スレッドのファイル、行、コメント本文と context.sh の出力からタスクを組み立てる。
   - 次の形式で /farm:sheep-implement を呼び出す。

     ```
     /farm:sheep-implement --pr <pr> --base <base> --upstream <dependencies の各ブランチ> <タスク>
     ```

   - 結果が success の場合は、手順 7 に進む。
   - 結果が stopped の場合は、次のスクリプトを実行して終了する。reason と detail を理由に書く。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/stop.sh mend <issue> <理由>
     ```

7. 返信
   - 各スレッドに、次のスクリプトを実行して返信する。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/reply.sh <pr> <commentId> <fixed|not-fixed|question|out-of-scope> <本文>
     ```

   - 種別
     - fixed: 修正して対応した。対応内容を書く。
     - not-fixed: 修正しなかった。理由を書く。
     - question: 対応方針についてユーザーへの質問。
     - out-of-scope: スコープ外として新規 Issue を起票した。新しい Issue の URL と、逸脱ポイント（別 Issue とした理由）を書く。
8. 終わり方
   - 次のスクリプトを実行する。question の返信が1つでもある場合は `--question` を付ける。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/finish.sh <issue> <pr> [--question]
     ```
9. Stack への取り込み
   - 手順 8 を `--question` なしで実行した場合だけ、/farm:sheep-stack を呼び出す。

     ```
     /farm:sheep-stack <issue>
     ```

## ガードレール

- 対象の PR の範囲だけで作業する。スコープ外の指摘は、PR では対応せず新規 Issue にする。
- マージはしない。
- スレッドを resolve しない。
