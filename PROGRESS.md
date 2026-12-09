# 現在の進捗

- 更新日：2026-12-09
- 状態：**未完了**。今回受け取った最新失敗はPlaywrightが木刀ボタンを可視タップ領域に入れられなかったこと。ブラウザ操作を、毎回canvas実寸とゲーム公開座標を読み直し、ScrollContainer中央へスクロールし、広めの可視範囲でマウス・タッチを試すよう修正した。失敗時は公開stateと直近座標を出す。再実行はChromiumが`content/browser/sandbox_host_linux.cc:41` / `Operation not permitted`で起動前停止し、この修正は未検証。旧木刀guard・exchange・finish画像3枚を保持。真剣・腕負傷・再戦の通し実画面は未確認。
- 環境：Godot 4.7.2 stable、burai-dev専用リポジトリ。MMA/他プロジェクトには触れていない。変更のcommit/pushなし。

## このサイクルの作業

- Playwright操作を修正。canvas実寸を取り直して公開位置をクリックし、未遷移ならタッチを試す。表示位置に合わせてScrollContainer中央でスクロールする。遷移しない場合のエラーにstateと座標履歴を含める。
- UIフロー試験の初期画面説明を「剣士作成」からデモ入口に更新。
- 過去の実ブラウザ実行から保存された木刀戦の構え・攻防・決着画像3枚を確認。いずれも390×844 PNGで、ゲームCanvasと試合状態が写っている。
- `./tools/test.sh` PASS。Godot editor import、headless起動、FightSim試験、UI/save-flow試験。
- ブラウザ検証用に実ゲーム内のボタン名とviewport相対位置を公開し、固定座標操作から位置追跡操作に変更。Node構文確認PASS。
- `./tools/export_web.sh`はbuildを出力したが、Godot editor設定保存とネットワークlistenにsandbox由来エラーを記録。これだけでWeb実行成功とはしない。
- 受領した入口クリック試行は「Game button never entered the visible tap area: 木刀戦を見る」でFAIL。入力ループを修正した後の`node tools/check_combat_demo_web.mjs`はChromium起動時に`content/browser/sandbox_host_linux.cc:41` / `Operation not permitted`で停止。修正版は未確認。

## 次の作業

1. Chromiumを起動できるBURAI環境で`node tools/check_combat_demo_web.mjs`を実行。今回の座標・スクロール修正を実証し、木刀・真剣・腕負傷の全シナリオ、再戦・入口復帰、再度完走まで確認する。
2. 木刀・真剣のguard／exchange／finishと腕負傷の両手・片手遷移・finishを`docs/screenshots/`へ保存し、動作が読める画像か確認する。
3. 3シナリオ、再戦・入口復帰・再完走を実ブラウザで通し、4条件の画像とstateが揃うまで`BURAI_DEMO_COMPLETE`を付けない。
