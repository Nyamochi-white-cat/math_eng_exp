# 数理工学実験

数理工学実験のプログラム、実験結果、レポートをまとめるリポジトリです。

- [nla/](nla/README.md): 数値線形代数
- [opt/](opt/README.md): 連続最適化
- [fft/](fft/README.md): 高速フーリエ変換
- [ode/](ode/README.md): 常微分方程式
- `report/`: 過去レポートの参照資料（ローカルのみ）

## 共通の構成

リポジトリ直下の `common.mk` に C++ テーマ（`nla`・`opt`・`fft`）のビルド・実行・作図・組版の共通ルールがあります。`ode/` は Rust（Cargo）構成のため、独自の `Makefile` で同じ `make` インターフェースを提供しています。

```text
<topic>/
├── README.md
├── Makefile
├── src/                  # 課題ごとのプログラム（C++は assignment*.cpp）
├── main.gp               # gnuplot の描画処理
├── data/                 # 保存した実験結果
├── materials/            # 配布資料と入力データ（必要なテーマのみ）
├── plots/                # 課題別の作図スクリプト（必要なテーマのみ）
├── figure/               # レポートで使う図
├── build/                # 実行ファイルと .cache/ の実行済み印
└── report/
    ├── main.tex          # レポート本文
    └── build/            # main.pdf、main.log など
```

`fft/` では配布資料を `materials/` に置き、`main.gp` が `plots/` 内のスクリプトを読み込みます。`nla/results.py` は保存済みデータを集計して `nla/report/generated/` に出力します。`ode/` では Rust（Cargo）構成として `Cargo.toml`、`src/lib.rs`、`src/bin/assignment*.rs`、`target/` を使用します。

新しいテーマのレポートは `templates/report_main.tex` を `<topic>/report/main.tex` にコピーして作成します。「要確認」を実際の情報に置き換えてください。共通の組版設定は `templates/report_preamble.tex` にあります。

Gitではソースコード、作図スクリプト、共通設定、READMEを管理します。`<topic>/build/`、`<topic>/target/`、`<topic>/materials/`、`<topic>/report/`、リポジトリ直下の `report/`、各テーマの `data/` と `figure/` の中身、`.vscode/`、`.DS_Store` はローカルに保持します。`data/` と `figure/` の `.gitkeep` は管理対象に含めます。追跡済みの図は引き続きGitで管理します。

## 環境

- C++20 対応のコンパイラ（既定は `clang++`）と Eigen 3（`nla`・`opt`・`fft`）
- Rust ツールチェーン（`cargo` / `rustc`、`ode` で使用）
- 図の生成: gnuplot（`nla` の集計と `fft` のピーク検出には Python 3 も使用）
- PDFの生成: Tectonic、Helvetica・Menlo、和文フォント
- `opt` の課題6: OSQP

Eigenの既定パスは `/opt/homebrew/include/eigen3` です。異なる場合は `make EIGEN3_INCLUDE=/usr/include/eigen3` のように指定できます。Tectonicの既定パスは `~/.local/bin/tectonic` で、`make report TECTONIC=/path/to/tectonic` で変更できます。

## 共通の操作

対象のテーマディレクトリ `<topic>/` で実行します。

```sh
make                    # src/assignment*.cpp を build/ にビルド
make run                # 未実行または更新されたプログラムを実行
make run-assignment1    # 課題1を毎回実行
make plot               # 保存済みデータなどから図を生成
make report             # report/build/main.pdf を生成
make clean              # build/ と report/build/ を削除
```

実験結果は `data/` に保存されます。`make run` は `build/.cache/` の印で実行済みかを判定し、ソースや実行ファイルが更新されるまで再実行しません。再実行すると該当する結果ファイルが上書きされるため、残したい結果は実行前に別途保存してください。

`make plot` と `make report` は実験プログラムを実行しません。図がない場合やデータを更新した場合は、`make plot` の後に `make report` を実行してください。`nla` ではどちらのコマンドでも集計ファイルを更新します。本文の数値や考察は自動更新されません。

`make clean` は元データ・図・本文・集計ファイルを残します。実行済みの印は消えるため、その後の `make run` は再実行になります。PDF生成時に不足する組版ファイルはTectonicが取得します。本文やデータを外部のコンパイルサービスへ送る処理はありません。
