# 現在の進捗

- 更新日：2026-12-09
- 状態：初回プレイアブル試作の主要フローを実装。共有VMのMMAランナーは停止状態。
- 環境：Azure VM `mma-dev-01`、新規ユーザー`burai-dev`、Godot 4.7.2 stable。MMAユーザー・プロジェクトと分離。
- プロジェクト：`/home/burai-dev/projects/burai`。ローカルGit `main`、初回コミット`f958bfe`。専用SSH Deploy Keyを用意し、GitHub Remoteは`git@github-burai:sekireifx/burai.git`に設定。GitHub側のPrivate Repository作成と鍵登録待ち。

## 実装済み

- 剣豪作成、江戸の道場稽古、宿場への旅、宿泊、二日仕事、真剣勝負、安全帰還、隠遁。
- 固定60HzのAI剣戟、準備・攻撃・立て直し、間合い・ガード・回避、スタミナとseed再現。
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
- 初回コミット`f958bfe`作成済み。GitHubへのpushは、GitHub側でPrivate Repositoryが作成されDeploy Keyが登録されるまで保留。

## 次の作業

1. GitHub上のPrivate Repository `sekireifx/burai`を作成し、専用Deploy Key（公開鍵は納品メッセージに提示）をwrite access付きで登録してmainへ初回push。
2. GUI描画キャプチャか実機画面でレイアウトを確認。現VMのGodot headless rendererでは画面キャプチャAPIが利用できない。
3. 利用可能な表示環境が整い次第、視認性・音量・タッチ操作を確認しROADMAPを更新。
