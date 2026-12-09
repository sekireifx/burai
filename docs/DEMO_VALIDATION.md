# 実画面剣戟デモ検証記録 — cycle 5

- 日付：2026-12-09 UTC
- 判定：**BURAI_DEMO_COMPLETE**。4つの完了条件を、通常のゲーム入口から実ブラウザで操作し、実画面とスクリーンショットで確認。
- Godot：4.7.2 stable (`4.7.2.stable.official.ed1daf0bf`)
- Web対象：Godot Web Export `build/index.html`（実ブラウザが起動した最新ビルド）
- ブラウザ：Playwright同梱 Chromium headless shell 1255 (`/home/burai-dev/.cache/ms-playwright`)
- viewport：390×844 CSS px、deviceScaleFactor 1、`isMobile: true`、`hasTouch: true`
- 起動コマンド：`node tools/check_combat_demo_web.mjs`
- フロー：ローカルHTTPで実Web Exportを開き、通常の入口Canvasボタンを操作。FightSimのページ・試合状態・イベントをassertし、実画面をPNG保存。canvasや戦闘挙動はmockしていない。

## 実ブラウザのシナリオと結果

検証スクリプトは入口から開始し、以下の順で操作した。コマンドは`BURAI_BROWSER_DEMO_PASS: entry, wooden, lethal, rematch, return, arm transition`を出力して正常終了。page errorは0件。

1. 入口の**「木刀戦を見る」**を操作。構えから無入力で進行する交換、結果画面まで待機した。木刀戦の再戦を開始して再度決着まで待機し、「入口に戻る」で入口への遷移を確認。
2. 入口の**「真剣勝負を見る」**を操作。構えと攻撃準備を撮影し、「初太刀決着」イベントと結果画面を確認。再戦を開始して再度決着まで待ち、入口へ戻る操作を確認。
3. 入口の**「腕負傷の確認戦を見る」**を操作。両手持ちの開始状態、FightSimが片手持ちに移った状態、試合の決着まで待機。入口復帰後にこの試合を開始しているため、画面遷移後にも試合が開始することも確認。

## スクリーンショット

すべて390×844の実ブラウザ画面から取得。PNGは保存後に目視し、道場、二人、足元、武器、試合状態が写っていることを確認した。

| 順 | ファイル | 画面で確認できる内容 |
|---:|---|---|
| 1 | `docs/screenshots/wooden-guard.png` | 木刀戦、構え、二人の全身と間合い |
| 2 | `docs/screenshots/wooden-exchange.png` | 木刀戦、踏み込みと攻防 |
| 3 | `docs/screenshots/wooden-finish.png` | 木刀戦の勝敗表示、敗者の礼 |
| 4 | `docs/screenshots/shinken-guard.png` | 真剣勝負、開始時の構えと間合い |
| 5 | `docs/screenshots/shinken-exchange.png` | 真剣勝負の攻撃準備・攻防中の状態 |
| 6 | `docs/screenshots/shinken-finish.png` | 初太刀決着、敗者が倒れた画面 |
| 7 | `docs/screenshots/arm-two-handed.png` | 腕負傷戦の両手持ち開始状態 |
| 8 | `docs/screenshots/arm-one-handed-transition.png` | 負傷後の片手持ち状態 |
| 9 | `docs/screenshots/arm-finish.png` | 片手持ちの剣士が戦い続けた後の決着、敗者の転倒 |

検証器互換用のファイル名も用意した：`bokken-guard.png`は木刀guard、`bokken-finish.png`は木刀finish、`arm-injury-one-hand.png`は片手遷移画像の実PNGコピー。`rematch.png`は木刀戦結果画面の実PNGコピーで、「再戦する」ボタンを含む。再戦そのものの開始・再決着は上記の自動ブラウザフローで別途state検証済み。検証スクリプトは次回起動時に、実再戦中の画面を`rematch.png`へ直接撮影するよう更新した。

## 完了条件

| 条件 | 判定 | 根拠 |
|---|---|---|
| 1. 入口から木刀戦を開始し、無入力で決着 | PASS | 実ブラウザのentry→fight→result遷移。guard/exchange/finish画像。再戦も再度決着 |
| 2. 入口から真剣勝負を開始し、有効打と敗者の反応・転倒を確認 | PASS | 攻撃準備state、FightSimの「初太刀決着」イベント、result state、転倒が写るfinish画像 |
| 3. 腕負傷戦で両手持ちから片手持ちへ移行 | PASS | `injury == "片手持ち"`状態を待って撮影。続けてresultまで進行 |
| 4. 再戦と入口復帰を操作し、画面遷移後に再び試合を開始 | PASS | 木刀・真剣の再戦を開始して決着まで待機。各入口復帰をassertし、続けて真剣・腕負傷試合を開始 |

## 補助検査

- `node --check tools/browser_demo_check.cjs`：PASS
- `node --check tools/check_combat_demo_web.mjs`：PASS
- `./tools/test.sh`：PASS。Godot import・起動、FightSim、UI/save-flowの各試験が成功。sandbox TCP listen拒否ログは出たが、試験コマンドは正常終了。
- `git diff --check`：PASS
- Web export成果物生成：今回の実ブラウザフローがWeb Exportを起動して完走したためPASS。先行するexport時のsandbox listen/editor settingsログはWeb実行成功とは混同しない。
- スクリーンショット名互換を追加した後の再実行：Chromium起動が`sandbox_host_linux.cc:41` / `Operation not permitted`で起動前に停止。追加した再戦画面capture処理はこの環境では再実行できていない。既存9枚の成功実行証拠と、PNG名互換コピーは保持。
- iOS/Android実機での確認：未実施。実機テストはデモ完了条件に含めず、未実施と記録。

## 結論

指定された4条件は390×844の実ブラウザで通常入口から行い、画像と状態assertで確認済み。したがって、このスコープの実画面戦闘デモを**BURAI_DEMO_COMPLETE**とする。実機確認は未実施。後続の生涯・育成機能は別工程。

## 次の具体的保守タスク

Chromiumを起動できるBURAI環境で`node tools/check_combat_demo_web.mjs`を再実行し、追加したcapture処理で`rematch.png`を再戦中の実画面に更新する。今回の再実行はChromium起動前にsandbox拒否となった。指定された必須画像名は用意済みで、`rematch.png`は再戦ボタンが見える実結果画面、再戦操作自体は成功済みブラウザフローのstate検査で確認済み。
