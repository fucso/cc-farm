---
name: mend
description: changes requested のレビューコメントに対応して、PR を修正する。レビューコメントへの対応を頼まれたときに使う（例: "/sheep:mend 12"、"PR #12 のレビューに対応して"）。実装の進め方は pstack の poteto-mode に、自己レビューは interrogate に委譲する。マージはしない。
argument-hint: "[PR番号またはURL]"
---

# mend

- changes requested のレビューコメントに対応し、PR を更新するスキル。
- 実装から CI 監視までは /sheep:implement に委譲する。
- 進め方は graze と対称にする。

## 引数

- pr（必須）: 現在のリポジトリの PR 番号または URL。$ARGUMENTS で受け取る。
- 対象の Issue は PR から特定する。
- pr が無い場合は、他のことをする前にまず聞く。

## 手順

1. 規約の把握
   - /commons:common-sense を呼び出し、farm の規約と状態の流れを把握する。
2. 対象スレッドの取得
   - 次のスクリプトで、対応対象のスレッドを JSON で取得する。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/threads.sh <pr>
     ```

   - 対象が無い場合は、何も変更せずに終了する。
3. 着手
   - 次のスクリプトで、PR のブランチをチェックアウトし、Issue を in-progress にし、取り込む依存先の PR を決める。
   - 1行目に Issue 番号、2行目以降に PR のマージ先（base）と依存先の PR（dependencies）の JSON が出力される。
   - マージ先が closed になった依存先のブランチであれば、マージ先を既定ブランチに付け替える。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/start.sh <pr>
     ```

4. 実装
   - 依存先の PR がある場合は、その本文・レビューコメント・変更内容を確認し、仕様の変更を把握する。
   - 対象スレッドのファイル、行、コメント本文からタスクを組み立て、--pr に PR 番号を、--base に base を、--upstream に dependencies の各ブランチを付けて /sheep:implement を呼び出す。
   - 結果が success の場合は、手順 5 に進む。
   - 結果が stopped の場合は、次のコマンドで止まって終了する。reason と detail を理由に書く。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/stop.sh mend <issue> <理由>
     ```

5. 返信
   - 対応した各スレッドに、次のスクリプトで返信する。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/reply.sh <pr> <commentId> <fixed|not-fixed|question> <本文>
     ```

   - 種別
     - fixed: 修正して対応した。対応内容を書く。
     - not-fixed: 修正しなかった。理由を書く。
     - question: 対応方針についてユーザーへの質問。
6. 終わり方
   - 次のスクリプトを実行する。question の返信が1つでもある場合は `--question` を付ける。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/finish.sh <issue> <pr> [--question]
     ```

## ガードレール

- 対象の PR の範囲だけで作業する。
- マージはしない。
- スレッドを resolve しない。
