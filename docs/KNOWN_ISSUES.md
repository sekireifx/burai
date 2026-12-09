# 既知の制約

- **デモ未完了**：今回受け取った検証エラーは「Game button never entered the visible tap area: 木刀戦を見る」。canvas実寸・ゲーム公開ボタン位置を再取得し、ScrollContainer中央へのスクロール後にマウスとタッチを試し、失敗時に座標履歴とstateを出すよう修正した。修正後のChromium起動はsandboxの`Operation not permitted`で拒否され実証できていない。`BURAI_DEMO_COMPLETE`は付けていない。
- 過去の実ブラウザ実行で入口→木刀戦→決着まで到達し、390×844のguard・exchange・finish画像を得た。今回の入口再確認は可視領域エラーで失敗。その後の入力修正はChromium起動前で未実行。再戦も未確認。
- 真剣の攻撃準備phaseを使ったexchange assertionと腕負傷試合の終了待機をスクリプトへ追加したが、実画面では未確認。
- 真剣勝負の実画面、腕負傷時の両手から片手への画面遷移、再戦後の完走、JavaScriptエラーなしは未確認。iOS/Android実機と実タッチ端末も未試験。
- `./tools/test.sh`のGodot 4.7.2 import、起動、FightSim、UI/save-flow試験はPASS。これらはCanvas画面の代替ではない。
- Web Exportは成果物を出した一方、sandboxのlisten/editor設定保存エラーが出力にある。書き出し物のブラウザ実行は別途必要。
- 手描き図形の仮アニメーションと合成音を使用。試作バランス、セーブversion移行・復旧は未対応。後続の育成・経済等はデモ完了まで範囲外。
- 公開配信、課金、広告は行わない。
