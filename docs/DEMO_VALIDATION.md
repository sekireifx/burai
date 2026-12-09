# 実画面剣戟デモ検証記録

- 日付：2026-12-09 UTC
- 判定：**未完了。`BURAI_DEMO_COMPLETE`は付与しない。** 実ブラウザから入口操作・画面観察・スクリーンショット採取が未実施。
- Engine：Godot 4.7.2 stable (`4.7.2.stable.official.ed1daf0bf`)
- Web出力：`./tools/export_web.sh` 成功。`build/index.html`以下を再生成。
- 想定ブラウザ条件：Playwright同梱 Chromium 1255 headless shell、390×844 CSS px、`isMobile: true`、`hasTouch: true`、deviceScaleFactor 1。
- 実測ブラウザ/viewport：Chromiumが起動前に終了したため、ブラウザはページを描画せず、390×844は指定値のみで実表示値ではない。

## このサイクルで実施した検証

| シナリオ / 検証 | 結果 | 実測と証拠 |
|---|---|---|
| Godot editor import・スクリプト読込 | PASS | `./tools/test.sh`内で4.7.2により完了 |
| メインシーン headless 起動 | PASS | `./tools/test.sh`内の5秒起動完了 |
| FightSimロジック試験 | PASS | `BURAI_TESTS_PASS`。木刀非致死、固定seed再現、停止、負傷、初太刀等を含む |
| UI/セーブ回帰試験 | PASS | `BURAI_UI_FLOW_PASS`。既存試作の保存・復元を含む |
| 腕負傷シナリオの片手化と完走 | PASS（ロジックのみ） | headlessで2秒後に片手持ち、継続して決着を確認。画面遷移は未確認 |
| 固定seed木刀/真剣の完走 | PASS（ロジックのみ） | 開発時プローブは木刀8.5秒、真剣3.0秒。ブラウザ画面での時間計測ではない |
| Web Export | PASS | `./tools/export_web.sh`終了コード0。Godot editor設定の保存失敗ログは出たが、export出力は完了 |
| 必須パスのブラウザ確認スクリプト | PASS（存在・構文） | `tools/check_combat_demo_web.mjs`を追加しNodeから実行。既存の実Playwright確認処理を呼ぶ |
| ローカルWeb配信 | UNVERIFIED | チェック処理はChromium起動前に停止。HTTPページ要求まで到達したと確認できず |
| 入口から木刀戦・真剣勝負の実操作 | UNRUN | 画面描画・Canvasクリック前に停止 |
| 木刀/真剣の guard → exchange → finish | UNRUN | スクリーンショットなし |
| 腕負傷の両手持ち → 片手持ち画面遷移 | UNRUN | スクリーンショットなし |
| 再戦 → 入口復帰 → 再度の完走 | UNRUN | UI操作なし |
| JavaScript/page error の確認 | UNRUN | ページを開けていない |

## ブラウザ起動エラー

実行コマンド：`node tools/check_combat_demo_web.mjs`（内部で実Webビルドを配信し、Playwright Chromiumを起動する実確認を呼ぶ）。

ChromiumはPID 15で起動を試みた後、`content/browser/sandbox_host_linux.cc:41` の `Operation not permitted` で `SIGTRAP` 終了。これによりナビゲーション、390×844画面での入口操作、FightSim画面確認へ進めなかった。権限回避や外部ブラウザへの切り替えはしていない。サーバーのbind可否もこの実行では判定できない。

## スクリーンショット記録

実画像はまだ存在しない。以下のファイルは期待名であり、証拠として扱わない。

- `docs/screenshots/wooden-guard.png` — UNRUN
- `docs/screenshots/wooden-exchange.png` — UNRUN
- `docs/screenshots/wooden-finish.png` — UNRUN
- `docs/screenshots/shinken-guard.png` — UNRUN
- `docs/screenshots/shinken-exchange.png` — UNRUN
- `docs/screenshots/shinken-finish.png` — UNRUN
- `docs/screenshots/arm-two-handed.png` — UNRUN
- `docs/screenshots/arm-one-handed-transition.png` — UNRUN
- `docs/screenshots/arm-finish.png` — UNRUN

## 次の具体的作業

この環境で実行可能な次サイクルでは、まずCloud Desktopまたは同等の許可された実GUI/ブラウザで `build/` をローカル配信し、Godotの入口から木刀・真剣ボタンをそれぞれ押す。実際に見た390×844 viewportを記録し、guard・exchange・finish各画面を保存する。続けて両試合の再戦・入口復帰・再起動後の再完走と、腕負傷戦の両手から片手への画面遷移を確認する。操作不能または表示不良が見つかった場合はゲーム側を直し、`./tools/test.sh`と同ブラウザ確認を再実行してから画像・判定を更新する。全四条件を実画面で満たすまでは未完了のままとする。
