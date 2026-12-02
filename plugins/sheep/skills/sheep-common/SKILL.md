---
name: sheep-common
description: graze と mend が共通で従う前提、自己レビュー、CI 監視、終了手順、ガードレールを定義する。graze と mend の手順の最初に参照する。定義のみで、実行はしない。
user-invocable: false
---

# sheep-common

- graze と mend が共通で従う規約の定義。
- 実装の進め方そのものは pstack に委譲し、各スキルは入口・出口・ガードレールだけを持つ。

## 前提

- commons プラグインがインストールされていて、/commons:common-sense が使えること。
- pstack プラグイン（michael-denyer/pstack-claude）がインストールされていて、/pstack:poteto-mode と /pstack:interrogate が使えること。
- gh が利用可能で、認証済みであること。

## 実装の委譲

- /pstack:poteto-mode にタスクを渡して起動する。
- 完了条件として「実装と検証まで」を付け加える。それ以降の手順は呼び出し元のスキルが行うため、poteto-mode 側では行わない。
- playbook は指定しない。poteto-mode のルーターに選ばせる。
- 検証は poteto-mode の仕事であり、リポジトリに project の verify スキルがあればそれを使うのも poteto-mode 側の判断に含まれる。
- この環境で実検証が不可能な場合は、証跡を偽らず、その旨を報告先（PR 本文やコメントの返信）に明記する。

## 自己レビュー

- 差分に対して /pstack:interrogate を実行する。
- "act on" に分類された指摘は直す。

## CI 監視

- PR のチェックを監視し、自分の変更が原因の失敗は直す。
- 無関係な失敗や環境起因の失敗は、追いかけずに報告する。
- CI がグリーンになったら監視を終える。

## 終了手順

- 作業を続けられない場合の止まり方。
  - 隠れた依存が見つかった。
  - 人間の判断が要る。
  - 内容が曖昧、または既に完了している。
  - 自分では解消できない理由でブロックされている。
- 次のコマンドを、呼び出し元のスキル名と理由を添えて実行して終了する。

  ```
  farm-stop <skill> <issue> <理由>
  ```

- 明確な停止も正常な結果である。

## ガードレール

- マージはしない。
