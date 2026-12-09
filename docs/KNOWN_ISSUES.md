# 既知の制約

- **デモ未完了**：cycle 2のブラウザ実行は木刀戦後の結果画面で入口復帰待ちがtimeoutした。ゲーム内ボタン位置を追跡してタップする修正を入れたが、必須確認スクリプト`node tools/check_combat_demo_web.mjs`はChromium sandbox初期化の`Operation not permitted`でページ描画前に停止した。修正は未検証で`BURAI_DEMO_COMPLETE`は付けていない。
- 過去の実ブラウザ実行で入口→木刀戦→決着まで到達し、390×844のguard・exchange・finish画像を得た。再戦はその後未確認。cycle 2ではresult画面から戻る処理がtimeoutし、ボタン位置追跡方式に修正したがsandbox内で未実行。
- 真剣の攻撃準備phaseを使ったexchange assertionと腕負傷試合の終了待機をスクリプトへ追加したが、実画面では未確認。
- 真剣勝負の実画面、腕負傷時の両手から片手への画面遷移、再戦後の完走、JavaScriptエラーなしは未確認。iOS/Android実機と実タッチ端末も未試験。
- `./tools/test.sh`のGodot 4.7.2 import、起動、FightSim、UI/save-flow試験はPASS。これらはCanvas画面の代替ではない。
- Web Exportは成果物を出した一方、sandboxのlisten/editor設定保存エラーが出力にある。書き出し物のブラウザ実行は別途必要。
- 手描き図形の仮アニメーションと合成音を使用。試作バランス、セーブversion移行・復旧は未対応。後続の育成・経済等はデモ完了まで範囲外。
- 公開配信、課金、広告は行わない。
