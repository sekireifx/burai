# 現在の進捗

- 更新日：2026-12-09
- 状態：実画面自動剣戟デモは未完了。cycle 2の実行で木刀戦後の結果画面に残り、入口復帰待ちがtimeout（elapsed 14.93秒）。可変長結果ログと固定座標が原因の可能性が高く、ゲームの実ボタン表示位置をPlaywrightへ公開し、その位置へスクロールしてタップする検証に修正。Chromiumはsandboxの`Operation not permitted`で起動前に停止したため、修正操作は未検証。木刀の構え・攻防・決着画像3枚のみ過去実行で取得済み。真剣・腕負傷の実画面は未確認。
- 環境：Godot 4.7.2 stable、burai-dev専用リポジトリ。MMA/他プロジェクトには触れていない。変更のcommit/pushなし。

## このサイクルの作業

- Playwright確認スクリプトを修正。再戦ボタンを押す前に長くスクロールして、別の「入口に戻る」ボタンを押してしまう順序を解消した。画面入力をタッチtapへ変更し、phone-sized viewportでの確認にした。
- UIフロー試験の初期画面説明を「剣士作成」からデモ入口に更新。
- 過去の実ブラウザ実行から保存された木刀戦の構え・攻防・決着画像3枚を確認。いずれも390×844 PNGで、ゲームCanvasと試合状態が写っている。
- `./tools/test.sh` PASS。Godot editor import、headless起動、FightSim試験、UI/save-flow試験。
- ブラウザ検証用に実ゲーム内のボタン名とviewport相対位置を公開し、固定座標操作から位置追跡操作に変更。Node構文確認PASS。
- `./tools/export_web.sh`はbuildを出力したが、Godot editor設定保存とネットワークlistenにsandbox由来エラーを記録。これだけでWeb実行成功とはしない。
- 修正版の`node tools/check_combat_demo_web.mjs`はChromium起動時に`content/browser/sandbox_host_linux.cc:41` / `Operation not permitted`で停止。追加のno-sandbox flagsでも回避できず、修正操作は未確認。

## 次の作業

1. Chromiumを起動できるBURAI環境で`node tools/check_combat_demo_web.mjs`を実行。木刀・真剣・腕負傷の全シナリオ、再戦・入口復帰、再度完走まで確認する。
2. 木刀/真剣のguard・exchange・finishと腕負傷の両手・片手遷移・finishを`docs/screenshots/`へ保存し、画面内の動作が条件を満たすか目視確認する。
3. 実ブラウザ結果と証拠で全4完了条件が揃うまで`BURAI_DEMO_COMPLETE`を付けない。
