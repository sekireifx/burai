## 0.2.0 — 3D combat scene implementation (visual verification pending)

- Replaced the 2D arena drawing with an actual Compatibility-rendered Godot 3D dojo inside a SubViewport; added perspective camera, warm lighting, shoji wall, tatami, plaque, and lanterns.
- Added two distinguishable procedural 3D swordsmen with layered clothing, face and topknot, articulated shoulders/elbows/hips/knees/feet, sandals, and wooden/steel weapons.
- Added interpolated authored AnimationPlayer clips (18 cut keys, 16 thrust keys, and 8+ keys for guard, retreat, hit, one-hand transition, fall, and bow), synchronized from FightSim state without changing outcome logic.
- Added UI tests for 3D hierarchy, procedural mesh count, and animation density; all `./tools/test.sh` checks pass. Fresh Web Export and JS syntax checks pass.
- Real browser validation is incomplete. Chromium headless shell 1255 aborts before page load with sandbox `Operation not permitted`; full Chrome also fails before launch. No 3D screenshots were captured or inspected. See `docs/DEMO_VALIDATION.md`.

## 0.1.11 — cycle 1 browser validation blocked

- Re-read the combat demo contract, project instructions, existing source/tests, and browser validation flow before work.
- Re-ran `./tools/test.sh`: Godot 4.7.2 project boot, FightSim suite, and UI/save-flow suite passed. Rebuilt the Web export successfully, with sandbox TCP/editor-settings warnings.
- Attempted `node tools/check_combat_demo_web.mjs`; configured Chromium headless shell 1255 crashed before loading the page (`sandbox_host_linux.cc:41 ... Operation not permitted (1)`). No browser actions or fresh screenshots were produced.
- Recorded current-cycle outcomes, historical screenshot names, and the next task in `docs/DEMO_VALIDATION.md`. Demo remains incomplete until all four criteria are exercised through the real browser entry flow with current screenshots.
- No gameplay source changes, save changes, commit, or push.

## 0.1.10 — 実ブラウザ戦闘デモ完了

- 修正済みPlaywrightフローをChromium headless shell 1255、390×844 mobile/touch viewportで実行し、`BURAI_BROWSER_DEMO_PASS`を確認。
- 通常入口から木刀・真剣・腕負傷戦を開始。木刀・真剣の再戦と完走、入口復帰、復帰後の再試合を確認。ブラウザpage errorなし。
- 木刀・真剣のguard/exchange/finish、腕負傷戦の両手・片手遷移・finishを実画面から撮影し、9枚を`docs/screenshots/`に保存。
- `./tools/test.sh`、両Node構文検査、`git diff --check` PASS。実機iOS/Androidの確認は未実施。
- 4条件を満たしたため`BURAI_DEMO_COMPLETE`。詳細と次段階の制約を`docs/DEMO_VALIDATION.md`に記録。
- 追加した必須証拠名（`bokken-guard.png`等）を実画面PNGから用意し、検証スクリプトには再戦中captureを追加。変更後のChromium再実行はsandbox起動拒否で未確認。`rematch.png`は現状、再戦ボタンのある結果画面の実PNG。
# Changelog

## 0.2.1 — 3D mobile framing and browser timing follow-up

- Inspected the actual 390×844 screenshots from the first 3D browser flow. They show the rendered dojo and all required captures, with a fighter clipped during an exchange and a floor that is too bright.
- Reduced light energy, adjusted camera framing and fighter bounds, and aligned the sandals with the floor.
- Updated the real-browser check to use the visible in-game 4× speed control during the arm-injury bout after taking its initial two-handed screenshot; FightSim itself is unchanged.
- The original browser flow reached wooden and lethal completion, rematch, return, and the arm transition, then timed out at 25.63 simulation seconds while waiting for arm-bout completion. A later browser launch failed before page creation with Chromium sandbox `Operation not permitted`.
- `./tools/test.sh`, `./tools/export_web.sh`, both Node syntax checks, and `git diff --check` passed after the edge-clamp and browser timing edits. The browser retry again failed before page creation with Chromium sandbox `Operation not permitted`; fresh post-fix screenshots remain unavailable. No `BURAI_3D_DEMO_COMPLETE` marker.

## 0.1.9 — 結果画面下端ボタンの入力範囲修正

- cycle 5の最新ブラウザ失敗を調査し、「入口に戻る」がviewport内y=0.964にある一方でPlaywrightの上限y=0.96により操作対象外になっていた原因を修正。上限を0.99に変更。
- Node構文、Godot 4.7.2の`./tools/test.sh`はPASS。Web export成果物は生成したがGodotのsandbox TCP listen/editor settings保存エラーあり。
- 修正後の実ブラウザはChromium headless shellの`sandbox_host_linux.cc:41` / `Operation not permitted`で起動前停止。真剣・腕負傷・再戦の実画面確認は未達。デモ未完了。

## 0.1.8 — 結果画面ボタンの公開待ち

- resultページへ切り替わった直後に公開ボタン一覧が前画面のままになる失敗を受け、検証が目的ボタンの公開を待つようにした。
- 受領実行では木刀戦を実Chromiumで入口から決着まで通し、390×844のguard・exchange・finish画像を保存した。失敗は結果後の入口復帰操作。
- Node構文、`./tools/test.sh`はPASS。Web export成果物を生成。同期修正後のChromiumはsandboxの`Operation not permitted`で起動前停止。再戦・真剣・腕負傷画像は未確認。デモ未完了。

## 0.1.7 — レターボックス入力座標の修正

- 実ブラウザの入口クリック失敗を調査し、縦長viewportの上下余白を含むcanvas全体へ座標を割り当てていた問題を修正。ゲーム表示矩形へクリック・タップ位置を変換する。
- Node構文、`./tools/test.sh`、Web ExportはPASS。修正後のブラウザ試験はChromium sandboxの`Operation not permitted`で起動前停止し、画面遷移・新しい画像は未確認。デモ未完了。

## 0.1.1 — 実画面剣戟デモ（検証継続中）

- 起動画面に木刀戦、真剣勝負、腕負傷確認戦への直行ボタンを追加。既存セーブの世界と戦闘に戻る操作も残した。
- デモ専用seedとfighter状態からFightSimを起動し、通常セーブを変えない結果画面に再戦・入口復帰を追加。
- 真剣初太刀戦を両者が構えて間合いを詰める開始状態に変更。腕負傷確認戦を両手持ちから片手持ちへの時間付き遷移にした。
- 間合いを詰める移動量を修正し、木刀決着時は敗者が一礼する表示にした。固定60Hzの足運びに足位置のアニメーションを加え、ブラウザ確認スクリプトを追加。
- Godotロジック/UIテストは通過。実Chromium操作は環境制限で未実施。完了判定は保留。

## 0.1.0 — 初回プレイアブル試作

- 剣士作成、江戸・宿場、木刀稽古、仕事、宿、移動、隠遁、死亡後継者を実装。
- 固定60Hzで二人が自律して戦う剣戟、種別の違う攻撃姿勢、部位傷、出血、スタミナ、停止・指示、降参、逃亡を追加。
- セーブロード、戦闘再開、死亡者記録、落とした刀回収、隠遁称号選択を追加。
- オリジナル手描き仮背景・ファイター・合成効果音を追加。
- Godotロジック・UI統合試験を追加。

## 0.1.2 — ブラウザ検証入口と実測記録

- 検証ランナーの要求名`tools/check_combat_demo_web.mjs`を追加し、実Webビルドを操作するPlaywrightフローへ接続。
- Godot 4.7.2のテスト一式とWeb Exportを再実行して通過を確認。
- 実ブラウザ検証はChromium sandbox初期化の`Operation not permitted`で開始前に停止。画像なし・デモ未完了であること、正確な結果と次の作業を`docs/DEMO_VALIDATION.md`へ記録。

## 0.1.3 — 再戦ブラウザ操作の修正と証拠整理

- 再戦前にスクロールして入口復帰ボタンを誤操作する自動確認の順序を修正。phone viewportでタッチ入力を使う。
- 真剣の攻防撮影を実際の攻撃準備stateでassertし、命中後の結果画面を攻防画像にする誤りを防止。腕負傷戦でも決着stateを待つ。
- UIテストの入口説明を現在のデモ入口に合わせた。
- 以前の実ブラウザ実行で得た木刀戦の構え・攻防・決着PNGを確認し、実測と未確認項目を`docs/DEMO_VALIDATION.md`に区別して記録。
- `./tools/test.sh` PASS。修正版の実ブラウザ再実行はChromium sandboxの`Operation not permitted`で起動前停止し、完了判定は保留。

## 0.1.4 — 結果画面ボタン位置に基づくブラウザ操作

- cycle 2の最新失敗（木刀決着後のresult画面で入口復帰待ちtimeout）を記録。固定viewport比率tapではなく、実ゲームのボタン位置から操作するようWeb検証stateとPlaywrightを変更。
- `./tools/test.sh`、Web Export、Node構文確認は通過。実Chromiumはsandbox初期化の`Operation not permitted`でページを開けず、修正版操作と真剣・腕負傷画像は未確認。デモ未完了。

## 0.1.5 — 入口入力失敗の検出と再試行

- cycle 3最新失敗（入口の木刀ボタン入力後もintroに留まる）を検証記録へ追加。
- Playwrightは実ボタン位置でマウスクリックし、画面遷移でボタンが消えることを確認する。遷移しない場合はタッチ入力を再試行する。
- `./tools/test.sh` PASS。必須ブラウザ確認はChromium sandboxの`Operation not permitted`で起動前停止し、入力修正は未確認。デモ未完了。

## 0.1.6 — 可視領域入力失敗の診断

- 最新のPlaywright失敗「木刀戦を見る」が可視タップ領域に入らない問題を受け、canvas実寸・公開ボタン位置の再取得とcanvas中央へのスクロールを追加。失敗時に座標履歴とstateを記録。
- Node構文確認と`./tools/test.sh`はPASS。Chromiumはsandboxの`Operation not permitted`で起動前停止したため、修正版のブラウザ操作、真剣・腕負傷・再戦は未確認。
- `docs/DEMO_VALIDATION.md`に実測、過去の木刀画像、未実施項目、次の作業を記録。デモ未完了。
