# 現在の進捗

- 更新日：2026-12-09
- 状態：**BURAI_DEMO_COMPLETE**。cycle 5で実ブラウザ入口フローを完走し、木刀戦・真剣勝負・腕負傷の片手化・再戦と入口復帰後の再試合を確認した。
- 環境：Godot 4.7.2 stable。Playwright Chromium headless shell 1255、390×844 CSS px、deviceScaleFactor 1、mobile/touch有効。
- 検証：実ブラウザの直近成功ログで通しフローPASS、9枚の実画面PNGを確認。`./tools/test.sh`、両Node構文検査、`git diff --check` PASS。追加の互換ファイル名・再戦中撮影を入れた後のChromium再実行は起動前にsandbox拒否。
- iOS/Android実機では未確認。デモは未公開、commit/pushなし。既存ユーザーセーブはデモフローで変更されない。

## cycle 5で確認したこと

- 木刀と真剣の開幕ボタンを実入口で操作し、試合の開始から決着まで進むことを確認。
- 木刀・真剣とも結果画面から再戦を開始して再度決着し、入口へ戻る操作を確認。
- 真剣勝負では実際の攻撃準備state、「初太刀決着」イベント、倒れた敗者を確認。
- 腕負傷試合は両手持ちで始まり、片手持ちへ変化した後も戦い、決着することを確認。
- guard/exchange/finishと腕の両手・片手遷移を含む9枚を`docs/screenshots/`に保存し、目視確認。検証器互換名4枚も元の実画面PNGから作成。
- 結果画面下端の入口ボタンを除外していた自動化条件を0.99へ修正した状態で、通しフローが正常終了。
- 詳細な手順・環境・ファイル一覧・検査結果は`docs/DEMO_VALIDATION.md`。
- 次の具体的保守タスク：Chromiumを起動できるBURAI環境で`node tools/check_combat_demo_web.mjs`を再実行し、追加した`rematch.png`の再戦中captureを生成する。既存成功ログと証拠でデモ完了条件は満たしている。実機確認は未実施。

## 次

後続の育成・生涯・経済等に進む場合は、`docs/MASTER_PROMPT.md`の範囲を改めて確認して別工程で着手する。
