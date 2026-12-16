---
name: issue-design
description: farm の Issue の設計規約（Issue 形式、テンプレート、Issue の規模、ready の条件、詳細度評価）を定義する。Issue を起票・更新・評価する前に参照する。定義のみで、実行はしない。
user-invocable: false
---

# issue-design

- Issue の設計に関する規約の定義。
- このスキル自身は何も実行しない。規約を読んで、呼び出し元のスキルが従う。

## Issue 形式

- 節構成は、テンプレートファイルに従う。
  - templates/task.md: 通常の Issue。
  - templates/bug.md: バグの Issue。
- 種別は、GitHub の issue type で表す。
- 完了条件は、チェックボックスで3つまでにする。
- 設計は基本書かない。
- プロジェクトの成長に関わる判断は、背景・文脈に記録する。

## Issue の規模

- 1 Issue = 1セッション = 1 PR。
- 目的は1つにする。
- 単独で完了できること。

## 詳細度評価

- Issue の詳細度を3段階（idea / draft / ready）で評価する。
- 評価指標は criteria.json に定義している。
  - 段階は下から順に積み上がる。下の段階の指標をすべて満たし、かつその段階の指標をすべて満たす最も高い段階を、Issue の詳細度とする。
  - ready の条件は、ready の指標すべてを満たすこと。
- 詳細度はラベルで表す。ラベルの定義は common-sense の labels.json [farm:detail:] にある。
- 詳細度ラベルは排他とし、常に1つまで。評価し直したときは付け替える。
