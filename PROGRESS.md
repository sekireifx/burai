# 現在の進捗

- 更新日：2026-12-09
- 状態：ユーザーから戦闘画面未実装を指摘され、前回の完了扱いを撤回。今回の実画面自動剣戟デモを再開。共有VMのMMAランナーは停止状態。
- 環境：Azure VM `mma-dev-01`、新規ユーザー`burai-dev`、Godot 4.7.2 stable。MMAユーザー・プロジェクトと分離。MMA runner `active=false`のまま。
- プロジェクト：`/home/burai-dev/projects/burai`。GitHub Private `sekireifx/burai`の`main`へpush済み。専用SSH Deploy Keyを使用。今回の指示を`docs/DEMO_PROMPT.md`へ保存済み。
- BURAI runner：`/home/burai-dev/.local/lib/burai-runner/runner.py`と`~/.local/bin/burai-{start,status,logs,stop,resume}`を作成。`gpt-6-luna / medium`固定、ChatGPTログイン必須、APIキー環境変数を除去、72h/48 cycle上限、単一flock、資源監視、実テスト後に`feature/combat-demo`へcheckpoint/push。

## 実装済み

- 剣豪作成、江戸の道場稽古、宿場への旅、宿泊、二日仕事、真剣勝負、安全帰還、隠遁。
- 固定60Hzの試験用AI剣戟ロジックはあるが、ユーザーが入口から遊べる戦闘シーンが無く、本タスクは未達。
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
- `bash tools/test.sh`：上記全検証をクリーンな一時ユーザーデータ領域で再実行し、全件通過。実行後のGodotプロセス残留なし。
- 専用runnerのPython構文検査・tmux自己検査：通過。BURAIユーザー領域へPlaywrightとChromiumを個別導入し、390×844ブラウザのsmoke check通過。
- 初回コミット`f958bfe`を含む開発履歴をPrivateリポジトリ`sekireifx/burai`の`main`へpush済み。Web Export設定追加コミット`87d5598`。
- Godot 4.7.2公式Web Exportテンプレートを導入して`build/index.html`等を生成。初回ブラウザ確認で日本語フォント欠落を発見し、Noto Sans JP（SIL OFL）を同梱、画面文字列にも適用。
- Web起動・新規開始画面のみを目視確認した。試合を見せるものではないため、現プレビューは停止。
- `docs/DEMO_PROMPT.md`に今回のユーザー指示全文を保存し、`AGENTS.md`と`DECISIONS.md`に元の広範な仕様に優先することを記録。

## 次の作業

1. BURAI専用ユーザーにChatGPT device authを完了し、`burai-start`で指示を実行。
2. 実ブラウザ入口から試合を再生し、構え・攻防・決着と片手持ち変化を目視できるまで修正。
