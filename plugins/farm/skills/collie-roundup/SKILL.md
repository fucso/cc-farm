---
name: collie-roundup
description: GitHub の状態を見て、graze、mend、trail の dispatch とラベルの付け替えを行う。単発実行で、必要な処理を済ませて終了する。dispatch の実行を頼まれたときに使う（例: "/farm:collie-roundup"、"roundup して"）。
---

# roundup

- GitHub の状態を1回スキャンし、必要な dispatch とラベルの付け替えを行って終了するスキル。

## 前提

- farm プラグインがインストールされていて、/farm:common-sense が使えること。
- gh と jq が利用可能で、認証済みであること。
- claude の `--cloud` オプションと、疑似端末を割り当てる script コマンドが使えること。
- farm:status: のラベルがリポジトリに存在すること。
- dispatch 先の on the web の環境に、farm プラグイン（farm@cc-farm）がインストールされていること。

## 手順

1. 規約の把握
   - /farm:common-sense を呼び出し、farm の規約と状態の流れを把握する。
2. スキャンと実行
   - 次のスクリプトを実行する。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/run.sh

     return { dispatched: [{ issue, url }], failed: [{ issue, error }], relabeled: [Issue番号], stalledInProgress: [{ issue, since }], needsHuman: [Issue番号] }
     ```

3. 報告
   - 結果を ユーザーに報告する。
     - dispatched: dispatch したもの（セッションの URL を含む）
     - failed: dispatch に失敗したもの（原因を含む）
     - relabeled: ラベルを付け替えたもの
     - stalledInProgress: 閾値（thresholds.json）を超えて止まっている in-progress
     - needsHuman: 人間の判断待ちのもの
   - 該当が無い項目は「なし」と書く。
