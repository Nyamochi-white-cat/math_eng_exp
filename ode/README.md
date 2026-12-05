# 常微分方程式（ode）

基本の操作フローは[共通の使い方](../README.md)を参照してください。すべて `ode/` で実行します。このテーマでは Rust（Cargo）でプログラムを作成し、ビルドと実行のルールは `ode/Makefile` で定義しています。レポートの共通設定は `../templates/report_preamble.tex` にあります。

- `Cargo.toml`: クレート設定と依存関係
- `src/lib.rs`: 課題間で共有する数値解法などの共通モジュール
- `src/bin/assignment*.rs`: 課題ごとのプログラム（課題に合わせて追加）
- `data/`: 実験結果の保存先
- `main.gp`: gnuplot の描画処理
- `figure/`: レポートで使う図の保存先
- `target/`: ビルド成果物（`target/release/`）と実行済みの印（`target/.cache/`）
- `report/main.tex`: レポートのひな形（本人情報・日付・本文は未記入）
- `report/build/main.pdf`: `make report` によるPDFの出力先

`src/bin/assignment1.rs` などを追加すると、`make`・`make run`・`make run-assignment1` の対象に自動で含まれます。型確認・テスト・静的解析には `cargo check`・`cargo test`・`cargo clippy`・`cargo fmt` を使用できます。
