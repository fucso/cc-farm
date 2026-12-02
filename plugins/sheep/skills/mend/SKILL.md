---
name: mend
description: changes requested のレビューコメントに対応して、PR を修正する。レビューコメントへの対応を頼まれたときに使う（例: "/sheep:mend 12"、"PR #12 のレビューに対応して"）。実装の進め方は pstack の poteto-mode に、自己レビューは interrogate に委譲する。マージはしない。
argument-hint: "[PR番号またはURL]"
---

# mend

- changes requested のレビューコメントに対応し、PR を更新するスキル。
- 進め方は graze と対称にする。

## 引数

- pr（必須）: 現在のリポジトリの PR 番号または URL。$ARGUMENTS で受け取る。
- 対象の Issue は PR から特定する。
- pr が無い場合は、他のことをする前にまず聞く。

## 前提

- /sheep:sheep-common の「前提」に従う。

## 手順

1. 規約の把握
   - /sheep:sheep-common と /commons:common-sense を呼び出し、farm の規約と状態の流れを把握する。
2. 対象スレッドの取得
   - 次のスクリプトで、対応対象のスレッドを JSON で取得する。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/threads.sh <pr>
     ```

   - 対象が無い場合は、何も変更せずに終了する。
3. 着手
   - 次のスクリプトで、PR のブランチをチェックアウトし、Issue を in-progress にする。Issue 番号が出力される。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/start.sh <pr>
     ```

4. 実装
   - 対象スレッドのファイル、行、コメント本文からタスクを組み立てて、sheep-common の「実装の委譲」に従う。
   - push とコメント返信は後続の手順で行う。
   - 作業を続けられない問題が見つかった場合は、sheep-common の「終了手順」に従って止まる。
5. 自己レビュー
   - sheep-common の「自己レビュー」に従う。
6. push と返信
   - コミットは小さく、レビューしやすい単位に分けて push する。
   - 対応した各スレッドに、次のスクリプトで返信する。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/reply.sh <pr> <commentId> <fixed|not-fixed|question> <本文>
     ```

   - 種別
     - fixed: 修正して対応した。対応内容を書く。
     - not-fixed: 修正しなかった。理由を書く。
     - question: 対応方針についてユーザーへの質問。
7. CI 監視
   - sheep-common の「CI 監視」に従う。
8. 終わり方
   - 次のスクリプトを実行する。question の返信が1つでもある場合は `--question` を付ける。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/finish.sh <issue> <pr> [--question]
     ```

## ガードレール

- 対象の PR の範囲だけで作業する。
- sheep-common の「ガードレール」に従う。
- スレッドを resolve しない。
