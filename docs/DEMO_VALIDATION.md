# 実画面剣戟デモ検証記録 — cycle 3

- 日付：2026-12-09 UTC
- 判定：**未完了。`BURAI_DEMO_COMPLETE`なし。** 実ブラウザが起動せず、4完了条件すべての証拠は揃っていない。
- Godot：4.7.2 stable (`4.7.2.stable.official.ed1daf0bf`)
- 対象ビルド：Godot Web Export、リポジトリ内`build/`
- 実ブラウザ：Playwright同梱 Chromium 1255 headless shell。前回起動したページの画像サイズから実viewport 390×844 CSS px、deviceScaleFactor 1。モバイル/touch context。
- 必須入口：`node tools/check_combat_demo_web.mjs` → `tools/browser_demo_check.cjs`

## このサイクルの変更と再実行

前回の再失敗は木刀再戦後に`page: "result"`のまま、シミュレーションelapsed 14.93秒で「入口に戻る」を待ってタイムアウトしたもの。固定タップ座標が、可変長の結果ログとScrollContainerの位置に合わなかった。修正として`main.gd`から実ゲーム上のボタン名・表示位置をWeb検証stateに公開し、Playwrightは対象ボタンの実位置を追って可視範囲へスクロール後にタップするよう変更した。Canvasや戦闘状態のモックは行わない。

`./tools/test.sh`と`./tools/export_web.sh`を再実行した。Playwrightの必須入口`node tools/check_combat_demo_web.mjs`は引き続きページを開く前にChromium起動失敗（`content/browser/sandbox_host_linux.cc:41`、`Operation not permitted (1)`、SIGTRAP）。`--no-sandbox --disable-setuid-sandbox --disable-dev-shm-usage`でも同じ制約で失敗した。修正版タップ、再戦、真剣戦、腕負傷戦は未確認。Godotはnetwork listenとeditor settings保存にもsandbox関連エラーを出すが、Headless testは完了し、Web Export成果物も生成された。

## シナリオ・検証結果

| シナリオ/項目 | 結果 | 根拠と限界 |
|---|---|---|
| Godot import/起動、FightSim、UI/save-flow | PASS | 今回`./tools/test.sh`成功。Godot editorのimport・5秒起動、`BURAI_TESTS_PASS`、`BURAI_UI_FLOW_PASS`。 |
| ブラウザ操作のボタン解決 | 実装済み・未実行 | `scripts/main.gd`がボタン名とviewport内位置を公開し、Playwrightが画面内位置を使う。Chromium起動制限で操作の有効性は未検証。 |
| Web Export | 出力あり・警告あり | `./tools/export_web.sh`は出力を生成したが、sandbox由来のnetwork listen失敗とeditor設定保存エラーを記録。ブラウザ実行の証明ではない。 |
| 入口→木刀戦開始 | PASS（過去の実ブラウザ実行） | 390×844のCanvas画像に入口から開始した木刀戦が写る。再現シード8128。 |
| 入口「真剣勝負を見る」から開始 | UNRUN（実ブラウザ） | 最初の木刀戦後、再戦操作の誤りでブラウザ実行が止まった。 |
| 木刀・構え | PASS（過去の実ブラウザ実行） | `wooden-guard.png`。対戦者2人、武器、間合い、道場が描画されている。 |
| 木刀・攻防 | PASS（過去の実ブラウザ実行） | `wooden-exchange.png`。踏み込みと武器の接触状態が描画されている。 |
| 木刀・決着 | PASS（過去の実ブラウザ実行） | `wooden-finish.png`。結果画面に「若き剣士 勝利 — 稽古の一本」、決着後の両者と試合ログが写る。画像は実際のGodot Canvasから撮影された。 |
| 木刀・再戦 | FAIL（過去の実ブラウザ実行） | 最新失敗は`page: result`, `ended: true`, elapsed 14.93秒で入口復帰待ちがtimeout。固定座標が可変長ログとスクロール位置に合っていなかった。ボタン位置追跡へ修正したが未実行。 |
| 木刀・入口復帰 | PASS（過去の誤操作中に到達） | 上記失敗ログは実際に入口画面へ戻った状態を示す。ただし意図した手順での復帰操作と再戦後の確認ではないため、全条件を満たす証拠にはしない。 |
| 真剣戦・入口から有効打・転倒・決着 | UNRUN（修正版フロー） | 前回実行は木刀再戦で停止。ソース/ロジック試験のみ。画像なし。 |
| 腕負傷戦・両手から片手への画面遷移・完走 | UNRUN（実ブラウザ） | FightSim試験で負傷遷移と完走はPASS。画面画像なし。 |
| ボタン位置追跡タッチtap・再戦後完走・page errors | UNRUN | 修正版Chromium起動前停止。 |
| 実機iOS/Android | UNRUN | 実機なし。 |

## 保存済みスクリーンショット

以下は前回の実Playwright/Chromium実行で保存された390×844 PNG。全画像を開いて確認し、木刀の構え・攻防・決着として保持した。空のCanvasやモック画像ではない。真剣戦と負傷遷移はまだない。

- [wooden-guard.png](screenshots/wooden-guard.png) — 構えと間合い
- [wooden-exchange.png](screenshots/wooden-exchange.png) — 踏み込みと攻防
- [wooden-finish.png](screenshots/wooden-finish.png) — 一本後の勝利表示と結果ログ

今回の修正版を起動前にChromiumが拒否したため、以下の期待画像は未生成：`shinken-guard.png`、`shinken-exchange.png`、`shinken-finish.png`、`arm-two-handed.png`、`arm-one-handed-transition.png`、`arm-finish.png`。

## 今回のコマンド結果

- `./tools/test.sh` — PASS（Godot 4.7.2 import、main scene起動、FightSim、UI/save-flow）
- `./tools/export_web.sh` — Web出力生成。Godot editor settings保存とネットワークlistenでsandbox関連エラー表示あり。ブラウザ確認は別扱い。
- `node --check tools/browser_demo_check.cjs` — PASS
- `node --check tools/check_combat_demo_web.mjs` — PASS
- `node tools/check_combat_demo_web.mjs` — FAIL（Chromium sandbox起動拒否。ページ表示前）
- `node -e "...chromium.launch(... --no-sandbox ...)"` — FAIL（同じChromium `sandbox_host_linux.cc:41` / `Operation not permitted`）
- 共有Cloud Desktop/GUI操作ツール — このチャットでは提供されず。ローカルのChromium/Firefox実行ファイルも見つからなかった。ブラウザ制限を迂回する設定変更はしていない。

## 次の具体的作業

実ブラウザを起動できるBURAI環境で`node tools/check_combat_demo_web.mjs`を再実行する。今回追加した実ボタン位置追跡で、入口から木刀開始・決着・再戦完走・入口復帰を通し、その後真剣勝負と腕負傷の遷移・完走を検証する。guard/exchange/finishおよび両手・片手画像を`docs/screenshots/`へ保存する。4条件を通常の入口操作と画像で確認できるまで未完了を維持する。
