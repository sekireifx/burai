# 実画面剣戟デモ検証記録 — cycle 4

- 日付：2026-12-09 UTC
- 判定：**未完了。`BURAI_DEMO_COMPLETE`なし。** 今回の提示ログで発生した結果画面ボタン未検出を調べ、自動化が画面遷移後に新しいボタン公開を待つよう修正した。修正後のブラウザ実行はChromiumのOS sandbox制限でページ読込前に止まり、修正は実証できていない。
- Godot：4.7.2 stable (`4.7.2.stable.official.ed1daf0bf`)
- Web対象：Godot Web Export、`build/index.html`
- 要求ブラウザ：Playwright同梱 Chromium headless shell 1255 (`/home/burai-dev/.cache/ms-playwright`)
- 要求viewport：390×844 CSS px、deviceScaleFactor 1、`isMobile: true`、`hasTouch: true`
- 実ブラウザ入口：`node tools/check_combat_demo_web.mjs`。実Web ExportをローカルHTTPで開き、実Canvas上のゲームボタンを押し、公開されたFightSim状態を検査し、PNGを保存する。Canvasやゲーム挙動はモックしない。

## 今回解決した検証失敗

提示された最新ログは、木刀戦が終了し`page=result`になった後、自動化が「入口に戻る」を探した時にボタン一覧へ同ラベルが現れず失敗したもの。ログ上は`page=result`にもかかわらずボタン一覧は「1×」「2×」「4×」「Ⅱ 停止・指示」という戦闘画面の前状態だった。

Godot側は画面切替時に古いControlsを`queue_free()`し、同じ処理内でbrowser stateを公開してから新しい結果UIを構築する。状態公開時点では旧ControlがまだSceneTreeに残り、Playwrightは古い一覧を読む可能性がある。この同期問題に対し、`tools/browser_demo_check.cjs`は目的ボタンが未公開なら例外にせず、最大24回、100ms間隔で実際の公開状態を再取得するよう変更した。ボタン位置に基づくスクロール、canvasのレターボックス補正、実マウスクリックとタッチtap、画面遷移確認は維持。

## 今回の実行結果

| 確認項目 | 結果 | 内容 |
|---|---|---|
| Node構文 | PASS | `node --check tools/browser_demo_check.cjs` |
| Godot import・headless起動 | PASS | `./tools/test.sh`内のGodot 4.7.2 editor import/headless起動。sandbox TCP listen拒否の診断ログあり |
| FightSim試験 | PASS | `BURAI_TESTS_PASS: wooden, pause, fake surrender, replay, lethal scenario` |
| UI/save-flow試験 | PASS | `BURAI_UI_FLOW_PASS: demo entry, creation, suspend/resume, permadeath, sword recovery, retirement, title, aging` |
| Web Export | 成果物生成 | `./tools/export_web.sh`でbuild出力。sandbox TCP listenおよびeditor settings保存エラーがあり、Web実行の成功証拠とはしない |
| 提示された失敗の原因 | 原因特定・自動化を修正 | page=resultとControl一覧更新のタイミング差。修正後のブラウザでの解消確認は未実施 |
| 修正後のChromium起動 | FAIL・page load前 | `node tools/check_combat_demo_web.mjs`。headless shell 1255が`content/browser/sandbox_host_linux.cc:41: Check failed: . shutdown: Operation not permitted (1)`でSIGTRAP終了 |
| 木刀：通常入口から戦闘・決着 | PARTIAL PASS（受領実行） | 実Chromiumで入口から木刀戦終了まで進み、guard/exchange/finishを撮影。結果後の入口復帰操作で失敗 |
| 真剣：構え・攻撃・有効打・敗者転倒 | UNRUN | ブラウザ未起動 |
| 腕負傷：両手持ち→片手持ち→決着 | UNRUN | FightSim headless試験は通過。実画面は未確認 |
| 再戦・入口復帰・再試合完走 | UNRUN | 今回の対象だった結果画面ボタン処理を修正したが、ブラウザ起動前停止 |
| JavaScript page errorなし | UNRUN | pageが起動していない |
| 実機iOS/Android・実タッチ端末 | UNRUN | 実機なし |

## シナリオと画像記録

受領されたcycle 4実Chromium実行で保存された木刀画像は以下の3枚。390×844 PNGで目視確認し、構え画面に二人の全身・武器・足元・間合い、攻防画面に踏み込み、finish画面に結果と敗者の礼が写っている。この実行は続く「入口に戻る」操作で止まったため、再戦・復帰の証拠ではない。今回入れた同期修正後の実行はChromium起動前に停止しており、この3画像はその修正版を証明しない。

- `docs/screenshots/wooden-guard.png` — 木刀戦の構え、全身・武器・足元・間合い
- `docs/screenshots/wooden-exchange.png` — 木刀戦の踏み込み・攻防
- `docs/screenshots/wooden-finish.png` — 木刀戦の結果画面

未取得：`shinken-guard.png`、`shinken-exchange.png`、`shinken-finish.png`、`arm-two-handed.png`、`arm-one-handed-transition.png`、`arm-finish.png`、再戦後の完走画像。

Headlessシナリオ確認は実ブラウザの合格と区別する。既存FightSim/UI試験には固定seedの木刀標準戦、真剣初太刀戦、腕負傷シナリオ（初期右腕負傷、時間経過後の片手持ち移行、戦闘完走）、一時停止、降参、seed再現、snapshot復元が含まれる。

## 実行コマンド

- `node --check tools/browser_demo_check.cjs` — PASS。
- `./tools/test.sh` — PASS。Godot sandbox由来のTCP listen拒否ログあり。
- `./tools/export_web.sh` — Web成果物生成。TCP listen/editor settings保存エラーあり。
- `node tools/check_combat_demo_web.mjs` — FAIL。Chromium起動時の`Operation not permitted`、page load前停止。

## 次の具体的作業

Chromium headless shellを起動できるBURAI環境で`node tools/check_combat_demo_web.mjs`を実行する。通常の入口から木刀・真剣・腕負傷の試合を最後まで再生し、木刀・真剣の再戦、入口復帰、復帰後の再試合完走を確認する。新しい実画面画像とstateを揃え、JavaScript page errorがないことを確かめる。docs/DEMO_PROMPT.mdの4条件をすべて実ブラウザで実証するまでは未完了とする。
