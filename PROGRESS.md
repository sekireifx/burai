# 現在の進捗

- 更新日：2026-12-09
- 状態：**未完了**。今回提示されたログは木刀戦を通常入口から決着まで進め、木刀の構え・攻防・決着画像を保存した後、resultページの古いボタン一覧により入口復帰操作で失敗していた。ボタン一覧が更新されるまで待機する修正を加えた。Node構文、`./tools/test.sh`、Web exportはPASS。修正後再実行はChromiumが`content/browser/sandbox_host_linux.cc:41` / `Operation not permitted`で起動前停止し、待機修正は未検証。真剣・腕負傷・再戦後完走は未確認。
- 環境：Godot 4.7.2 stable、burai-dev専用リポジトリ。MMA/他プロジェクトには触れていない。変更のcommit/pushなし。

## このサイクルの作業

- 最新の入口クリック失敗を調査し、固定比率のviewportとcanvas全体の上下レターボックス差を原因として特定。公開ボタン位置をゲーム表示矩形へ写像してクリック・タップするよう修正。
- UIフロー試験の初期画面説明を「剣士作成」からデモ入口に更新。
- 過去の実ブラウザ実行から保存された木刀戦の構え・攻防・決着画像3枚を確認。いずれも390×844 PNGで、ゲームCanvasと試合状態が写っている。
- `./tools/test.sh` PASS。Godot editor import、headless起動、FightSim試験、UI/save-flow試験。
- ブラウザ検証用に実ゲーム内のボタン名とviewport相対位置を公開し、固定座標操作から位置追跡操作に変更。Node構文確認PASS。
- `./tools/export_web.sh`はbuildを出力したが、Godot editor設定保存とネットワークlistenにsandbox由来エラーを記録。これだけでWeb実行成功とはしない。
- 受領した入口クリック試行は「木刀戦を見る」が可視タップ領域に入らずFAIL。座標ずれの修正後、Web exportを再作成し`node tools/check_combat_demo_web.mjs`を実行したが、Chromiumが`content/browser/sandbox_host_linux.cc:41` / `Operation not permitted`で停止。修正版は未確認。
- cycle 4提示の最新失敗はresultページ状態と新しいボタン一覧の公開タイミングのずれ。目的ボタンが未検出なら最大24回・100ms間隔で状態を再取得する変更を`tools/browser_demo_check.cjs`へ追加。ゲーム状態や描画は模倣しない。
- 受領ログの木刀試合は実Chromiumで入口から決着まで到達し、`wooden-guard.png`・`wooden-exchange.png`・`wooden-finish.png`を390×844で保存。画像を目視確認し、二人の全身・武器・足元、踏み込み、結果画面が写ることを確認した。停止したのはその後の入口復帰ボタン検出。
- 修正後のブラウザ再実行はChromium headless shell 1255が`content/browser/sandbox_host_linux.cc:41: Check failed: . shutdown: Operation not permitted (1)`でSIGTRAPし、page load前に停止。待機修正を実証していない。
- cycle 4の`./tools/test.sh`はGodot 4.7.2 import/headless起動、FightSim、UI/save-flowまでPASS。sandbox TCP listen拒否ログあり。Node構文PASS。Web exportは成果物生成まで確認したが、TCP listen/editor settings保存のsandboxエラーがありWeb実行成功とは扱わない。

## 次の作業

1. Chromium headless shellを起動できるBURAI環境で`node tools/check_combat_demo_web.mjs`を実行し、結果画面のボタン一覧更新待ちを実証する。
2. 木刀画像は今回の入口→完走証拠として保持。真剣のguard／exchange／finishと腕負傷の両手・片手遷移・finishを実ブラウザから`docs/screenshots/`へ保存する。
3. 入口から両開幕ボタン、完走、再戦、入口復帰、再試合を通し、4条件の画像とstateが揃うまで`BURAI_DEMO_COMPLETE`を付けない。
