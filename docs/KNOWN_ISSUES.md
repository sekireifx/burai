# 既知の制約

- **デモ未完了**：viewport内の実ボタン座標への入力補正後、受領した実Chromium実行は入口から木刀戦の決着まで到達した。続く結果画面の入口復帰操作は古いボタン一覧で停止。公開状態更新を待つ修正後の再実行は、Chromiumの`content/browser/sandbox_host_linux.cc:41` / `Operation not permitted`で起動前停止した。`BURAI_DEMO_COMPLETE`は付けていない。
- cycle 4の最新ログではresultページ状態と新しいボタン一覧公開にフレーム差があり、結果ボタンが未検出だった。自動化側に公開待ちを追加したが、その再実行もChromium sandboxで起動できず未確認。
- cycle 4の受領実行は入口→木刀戦→決着まで実Chromiumで到達し、390×844のguard・exchange・finish画像を保存した。結果画面の「入口に戻る」検出で停止。今回この一覧更新待ちを修正したが、その後のChromium起動はsandbox拒否で未確認。再戦・入口復帰は未確認。
- 真剣の攻撃準備phaseを使ったexchange assertionと腕負傷試合の終了待機をスクリプトへ追加したが、実画面では未確認。
- 真剣勝負の実画面、腕負傷時の両手から片手への画面遷移、再戦後の完走、JavaScriptエラーなしは未確認。iOS/Android実機と実タッチ端末も未試験。
- `./tools/test.sh`のGodot 4.7.2 import、起動、FightSim、UI/save-flow試験はPASS。これらはCanvas画面の代替ではない。
- Web Exportは成果物を出した一方、sandboxのlisten/editor設定保存エラーが出力にある。書き出し物のブラウザ実行は別途必要。
- 手描き図形の仮アニメーションと合成音を使用。試作バランス、セーブversion移行・復旧は未対応。後続の育成・経済等はデモ完了まで範囲外。
- 公開配信、課金、広告は行わない。
