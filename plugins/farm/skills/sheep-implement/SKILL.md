---
name: sheep-implement
description: 渡されたタスクを実装し、自己レビューして push し、必要なら PR を作成して CI を監視する。実装の進め方は pstack の poteto-mode に、自己レビューは interrogate に委譲する。マージはしない。
argument-hint: "[--pr <PR番号>] --base <ブランチ> [--upstream <ブランチ>]... <タスク>"
hooks:
  PostToolUse:
    - matcher: "Skill"
      hooks:
        - type: command
          command: '"${CLAUDE_PLUGIN_ROOT}"/skills/sheep-implement/scripts/pstack-gate.sh record'
  PreToolUse:
    - matcher: "Bash"
      hooks:
        - type: command
          command: '"${CLAUDE_PLUGIN_ROOT}"/skills/sheep-implement/scripts/pstack-gate.sh check'
---

# implement

- 渡されたタスクを、実装から CI 監視まで進めるスキル。
- 実装の進め方そのものは pstack に委譲し、このスキルは入口・出口・ガードレールだけを持つ。

## 優先順位

- farm の手順と pstack の指示が衝突したら、pstack の指示を優先する。
- pstack のステップは省略しない。

## 引数

- --pr（任意）: 既存の PR 番号。省略した場合は PR を新規に作成する。
- --base（必須）: PR のマージ先。作業の最初に取り込み、新規に作成する PR のマージ先にする。
- --upstream（任意、複数可）: 作業の最初に、--base に続けて取り込むブランチ。
- タスク（必須）: 実装する内容。対象のファイルや行、要件を含む本文。$ARGUMENTS で受け取る。

## 前提

- pstack プラグイン（michael-denyer/pstack-claude）がインストールされていて、/pstack:poteto-mode と /pstack:interrogate が使えること。
- gh が利用可能で、認証済みであること。

## 手順

1. 取り込み
   - 次のスクリプトを実行する。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/merge-upstream.sh <base> [<upstream>...]

     return { status: "merged" } または { status: "conflict", branch: コンフリクトしたブランチ, files: [コンフリクトしたファイル] }（conflict の場合は非ゼロで終了）
     ```

   - conflict の場合は、files のコンフリクトを解消してコミットし、スクリプトを再実行する。
   - 解消に人間の判断が要る場合は、`git merge --abort` して、reason を needs-human にした stopped で終了する。
2. 実装
   - タスクを /pstack:poteto-mode に渡して起動する。
   - 完了条件として「実装と検証までで終わること」を付け加える。push 以降は後続の手順で行う。
   - playbook は Feature を指定し、ToDo に展開して進める。
   - コミットの前に /pstack:deslop を実行する。
   - 検証は poteto-mode の仕事であり、リポジトリに project の verify スキルがあればそれを使うのも poteto-mode 側の判断に含まれる。
   - この環境で実検証が不可能な場合は、証跡を偽らず、その旨を PR 本文に明記する。
3. 自己レビュー
   - 差分に対して /pstack:no-comments を実行し、その後に /pstack:interrogate を実行する。
   - "act on" に分類された指摘は直す。
   - それ以外で重要なものは、PR 本文に残して見えるようにする。
4. push
   - コミットは小さく、レビューしやすい単位に分ける。
   - 現在のブランチを push する。
5. PR 作成
   - --pr が無い場合だけ、ドラフトのプルリクエストを --base のブランチあてに作成する。
   - 本文には、変更の概要と検証の証跡（実行したことと観測した結果）を書く。
   - 本文に `## pstack 実施記録` の節を必ず含める。
     - playbook 名を書く。
     - `deslop`、`no-comments`、`unslop`、`technical-writing` を実施したかを書く。
     - `interrogate` の構成（モデル数と、指摘の再検証の有無）を書く。
   - 本文を /pstack:unslop と /pstack:technical-writing に通してから、ファイルに保存する。
   - 節が無い本文は、スクリプトが失敗して止まる。
   - 次のスクリプトを実行する。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/create-pr.sh <base> <title> <body-file>

     return { pr: 作成した PR の番号 }
     ```
6. CI 監視
   - PR のチェックを監視し、自分の変更が原因の失敗は直して push する。
   - 無関係な失敗や環境起因の失敗は、追いかけずに結果の注記に書く。
   - CI がグリーンになったら監視を終える。
7. 結果の報告
   - 次の「結果」の形式で、最後のメッセージに書く。

## 結果

- 成功した場合

  ```
  status: success
  pr: <PR番号>
  notes: <無関係な CI 失敗など、結果を受け取る側が知るべきこと>
  ```

- 途中で作業を続けられなくなった場合は、成功の形式とは別の形式で報告し、その時点で終了する。
  - reason は reasons.json の name から選ぶ。

  ```
  status: stopped
  pr: <PR番号。PR が存在する場合だけ書く>
  reason: <reasons.json の name>
  detail: <状況と、人間が判断するために必要なこと>
  ```

- 明確な停止も正常な結果である。

## ガードレール

- 渡されたタスクの範囲だけで作業する。
- マージはしない。
