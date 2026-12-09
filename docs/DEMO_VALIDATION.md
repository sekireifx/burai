# 実画面剣戟デモ検証記録 — cycle 3

- 日付：2026-12-09 UTC
- 判定：**未完了。`BURAI_DEMO_COMPLETE`なし。** 最新の入口操作失敗に合わせてブラウザ入力スクリプトを修正したが、修正後のChromiumはsandbox制限で起動せず、実ブラウザ確認できていない。
- Godot：4.7.2 stable (`4.7.2.stable.official.ed1daf0bf`)
- Web対象：Godot Web Export (`build/`)
- Browser構成：Playwright同梱 Chromium headless shell 1255。検証スクリプト設定は390×844 CSS px、deviceScaleFactor 1、mobile/touch context。今回のプロセスはページを開く前にChromium起動失敗。
- 実行入口：`node tools/check_combat_demo_web.mjs`（Playwrightで実ゲームCanvasを操作する `tools/browser_demo_check.cjs` を起動）

## 今回の修正

受領した最新失敗は `Game button never entered the visible tap area: 木刀戦を見る`。検証ループがボタンの可視領域を得られないまま終了していた。canvasのbounding boxを操作ごとに再取得し、ゲームが公開するButton位置でマウスクリック、未遷移時はタッチtapを試すよう変更した。対象が画面端にあるときはcanvas中央でwheel入力を送り、ボタン位置を再読込する。失敗メッセージには直近座標履歴とstateを含める。ゲーム状態、Canvas描画、FightSimはモックしない。

## シナリオ別結果

| 確認項目 | 結果 | 実測内容 |
|---|---|---|
| Godot import・headless起動 | PASS | `./tools/test.sh`でGodot 4.7.2 editor importと起動を実行。sandboxによるnetwork listenエラー表示あり。 |
| FightSimロジック試験 | PASS | `BURAI_TESTS_PASS: wooden, pause, fake surrender, replay, lethal scenario`。木刀非致死、固定step再現、負傷・真剣決着など。画面確認ではない。 |
| UI/save-flow試験 | PASS | `BURAI_UI_FLOW_PASS: demo entry, creation, suspend/resume, permadeath, sword recovery, retirement, title, aging`。UIメソッド試験であり実ブラウザフローではない。 |
| Node構文 | PASS | `node --check tools/browser_demo_check.cjs`、`node --check tools/check_combat_demo_web.mjs`。 |
| 最新の入口→木刀操作 | FAIL | 受領ログで「木刀戦を見る」が可視タップ領域に入らず終了。今回その入力ループを修正した。 |
| 修正後の実ブラウザ入口 | FAIL / 起動前 | 再実行時Chromiumが`content/browser/sandbox_host_linux.cc:41`の`Operation not permitted`でSIGTRAP終了。Canvas/page描画前で、修正を検証できず。 |
| 入口→木刀戦・決着 | PASS（過去の部分確認） | 過去の実Playwright実行で到達。今回の入力修正・再戦フロー確認には数えない。 |
| 木刀の再戦→決着→入口復帰→再完走 | UNRUN | 実ブラウザ未実施。 |
| 入口→真剣勝負、有効打、敗者の転倒 | UNRUN | 今回のブラウザはCanvas表示前に停止。 |
| 腕負傷戦の両手持ち→片手持ち→決着 | UNRUN | FightSim試験のみPASS。実画面の遷移未確認。 |
| 真剣戦の再戦・入口復帰・再完走 | UNRUN | 実ブラウザ未実施。 |
| JavaScript page errorなし | UNRUN | ページが起動していない。 |
| 実機iOS / Android・実タッチ端末 | UNRUN | 実機未使用。Playwright contextのtouch設定は実端末試験ではない。 |

## スクリーンショット

以下は以前の実ブラウザ実行で保存済みの画像で、今回の失敗後に撮影したものではない。実際のCanvasと剣士を含み、各390×844 PNG。

- `docs/screenshots/wooden-guard.png` — 木刀戦の構え、全身、足元、武器、間合い。
- `docs/screenshots/wooden-exchange.png` — 木刀戦の踏み込みと攻防。
- `docs/screenshots/wooden-finish.png` — 木刀戦の決着表示。

今回新規撮影した画像はなし。未取得：`shinken-guard.png`、`shinken-exchange.png`、`shinken-finish.png`、`arm-two-handed.png`、`arm-one-handed-transition.png`、`arm-finish.png`、再戦後の完走画像。

## 実行コマンドと結果

- `node --check tools/browser_demo_check.cjs && node --check tools/check_combat_demo_web.mjs` — PASS。
- `./tools/test.sh` — PASS。sandbox由来のGodot network listen診断あり。
- `node tools/check_combat_demo_web.mjs` — FAIL。Chromium headless shell 1255が`Operation not permitted`でpage load前に停止。今回の修正後も実ブラウザ試験は未達。
- Web Export、手動ブラウザ起動、iOS/Android実機試験 — 今回UNRUN。

## 次の具体的作業

1. burai-dev専用のChromium起動可能な環境で、Web Export後に`node tools/check_combat_demo_web.mjs`を再実行し、入口ボタン座標とスクロール修正を確認する。
2. 通常の入口から3シナリオを順に完走し、真剣の攻防・決着、腕負傷の両手から片手への変化を実画面で確かめ、上記ファイル名でスクリーンショットを保存する。
3. 木刀・真剣の再戦完走、入口復帰、復帰後の別試合完走とpage errorなしを実ブラウザで確認する。4条件の実画面証拠がそろうまで未完了を維持する。
