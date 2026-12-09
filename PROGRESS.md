# 現在の進捗

- 更新日：2026-12-09
- 状態：実画面自動剣戟デモを実装中。入口・戦闘画面・検証シナリオと必須名のブラウザ確認スクリプトは揃った。Godotロジック/UI試験とWeb Exportは通過したが、Chromiumがsandbox起動時にOperation not permittedで終了し、実ブラウザ操作・証拠画像は未実施。未完了。MMA環境にはアクセスしていない。
- 環境：Azure VM `mma-dev-01`、新規ユーザー`burai-dev`、Godot 4.7.2 stable。MMAユーザー・プロジェクトと分離。MMA runner `active=false`のまま。
- プロジェクト：`/home/burai-dev/projects/burai`。GitHub Private `sekireifx/burai`の`main`へpush済み。専用SSH Deploy Keyを使用。今回の指示を`docs/DEMO_PROMPT.md`へ保存済み。
- BURAI runner：`/home/burai-dev/.local/lib/burai-runner/runner.py`と`~/.local/bin/burai-{start,status,logs,stop,resume}`を作成。`gpt-6-luna / medium`固定、ChatGPTログイン必須、APIキー環境変数を除去、72h/48 cycle上限、単一flock、資源監視、実テスト後に`feature/combat-demo`へcheckpoint/push。

## 実装済み

- 剣豪作成、江戸の道場稽古、宿場への旅、宿泊、二日仕事、真剣勝負、安全帰還、隠遁。
- 最初の画面に「木刀戦を見る」「真剣勝負を見る」と腕負傷確認戦を追加。既存ユーザーの保存世界・保存中試合へ戻る導線も残した。
- 入口からデモ専用の固定seed戦を開始し、FightSimの時間・間合い・防御・負傷で決着する。デモ結果は通常のセーブデータを変更せず、結果画面に倒れた姿と再戦・入口復帰を表示。
- 真剣初太刀のシナリオを両者の構えから開始するよう修正。腕負傷シナリオは両手持ちから片手持ちへ遷移。
- 初期の足運びが1歩0.7pxで遅かった問題を修正。固定seedプローブで木刀8.5秒、真剣3.0秒、腕負傷戦36.6秒でFightSim決着することを確認。
- `tools/browser_demo_check.cjs`を追加。実WebビルドをPlaywright/Chromiumで操作し、構え・攻防・決着・腕の変化を保存する確認手順。
- 木刀の一本決着、非致死。真剣の部位別ダメージ、腕・脚傷、出血、失血、一撃決着。
- 手動停止で時間と出血が停止。峰打ち、構え、逃亡、降参、偽装降参を予約し安全境界で反映。
- 相手の降参、助命・とどめ。偽装降参を助命した場合は負傷なしの返り討ち。
- 進行中の試合スナップショット保存、死亡後の後継者、隠遁記録、称号選択、30日間の刀買戻し。
- 簡易和室背景、手描き剣豪パーツ、行動別合成音、音オン/オフ。

## 実測

- `godot --headless --path . --editor --quit`：Godot import/スクリプト読込通過。
- `godot --headless --path . --quit-after 5`：メインシーン起動通過。
- `godot --headless --path . --script res://tests/run_tests.gd`：BURAI_TESTS_PASS。
- `godot --headless --path . --script res://tests/ui_flow.gd`：BURAI_UI_FLOW_PASS。
- `./tools/test.sh`：Godot 4.7.2 headless import、起動、ロジック/UIフロー全件通過。腕負傷テストは両手から片手への遷移を検証。`./tools/export_web.sh`も終了コード0。
- `node tools/check_combat_demo_web.mjs`を実行したがChromium sandbox起動が`Operation not permitted`で停止。ページ操作・画像は未実施。詳細は`docs/DEMO_VALIDATION.md`。
- 初回コミット`f958bfe`を含む開発履歴をPrivateリポジトリ`sekireifx/burai`の`main`へpush済み。Web Export設定追加コミット`87d5598`。
- Godot 4.7.2公式Web Exportテンプレートを導入して`build/index.html`等を生成。初回ブラウザ確認で日本語フォント欠落を発見し、Noto Sans JP（SIL OFL）を同梱、画面文字列にも適用。
- Web起動・新規開始画面のみを目視確認した。試合を見せるものではないため、現プレビューは停止。
- `docs/DEMO_PROMPT.md`に今回のユーザー指示全文を保存し、`AGENTS.md`と`DECISIONS.md`に元の広範な仕様に優先することを記録。

## 次の作業

1. 許可されたGUI/ブラウザ環境でWeb版を実起動し、入口・全シナリオ・再戦/入口復帰を検証。スクリプト入口は`node tools/check_combat_demo_web.mjs`。
2. `docs/screenshots/`の構え・攻防・決着・片手持ち画像を確認し、実画面で未達があればゲーム側を修正してから完了判定する。
