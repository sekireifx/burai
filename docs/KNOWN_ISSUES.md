# 既知の制約

- **今回の主要未達**：デモの実画面を実ブラウザで検証できていない。必須スクリプト`node tools/check_combat_demo_web.mjs`は存在し実行したが、Chromiumがsandbox初期化の`Operation not permitted`で停止し、ページ描画・入口操作・スクリーンショットへ進めなかった。`BURAI_DEMO_COMPLETE`は未付与。詳細は`docs/DEMO_VALIDATION.md`。
- Godot 4.7.2 headlessのimport、起動、ロジック/UI統合テストは通過。Web Exportは生成できるが、headlessテストはブラウザ描画確認の代替にならない。
- iOS/Android実機とタッチ端末は未試験。ファイターは手描き線・図形で、完成スプライトや滑らかなリグではない。効果音は短いランタイム合成音。
- 対戦相手の関係値、複数仕事、複数宿場、鍛冶、オンラインは未実装。これは現在のデモ範囲外。
- 時間切れ採点、失血量、寿命、決闘頻度などは仮数値で、ゲームバランス調整が必要。セーブはversion=1のみで、破損時復旧・過去version移行は未実装。
- 公開配信は行わない。WebビルドはこのPC上での検証用。
