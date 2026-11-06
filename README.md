# 数理工学実験

数理工学実験のプログラム、実験結果、レポートをまとめるリポジトリです。

- [nla/](nla/README.md): 数値線形代数
- [opt/](opt/README.md): 連続最適化
- `report/`: 過去レポートの参照資料（ローカルのみ）

## 共通の構成

```text
nla/ または opt/
├── README.md
├── Makefile
├── assignment*.cpp       # 課題ごとのプログラム
├── main.gp               # gnuplot の描画処理
├── data/                 # 保存した実験結果
├── figure/               # レポートで使う図
├── build/                # 実行ファイルと .cache/ の実行済み印
└── report/
    ├── main.tex          # レポート本文
    └── build/            # main.pdf、main.log など
```

`nla/report/` には、保存済みデータを集計する `results.py` と、その出力先 `generated/` もあります。`opt` にはこの集計処理がないため、同じ名前の空フォルダは作りません。

Gitではプログラム・作図スクリプト・設定・READMEを管理します。実験出力の `data/*.dat` はローカルに保持し、Gitから除外します。個人情報を含むレポートも、本文・PDF・集計スクリプトを含めて `nla/report/`・`opt/report/` 全体をローカルのみで保持します。過去レポートの `report/`、ビルド成果物の `nla/build/`・`opt/build/`、生成図も除外します。すでに追跡されている図は引き続き管理されます。

## 環境

- C++20 対応のコンパイラ（既定は `clang++`）と Eigen 3
- 図の生成: gnuplot（`nla` の集計には Python 3 も使用）
- PDFの生成: Tectonic、Helvetica・Menlo、和文フォント
- `opt` の課題6: OSQP

Eigenの既定パスは `/opt/homebrew/include/eigen3` です。異なる場合は `make EIGEN3_INCLUDE=/usr/include/eigen3` のように指定できます。Tectonicの既定パスは `~/.local/bin/tectonic` で、`make report TECTONIC=/path/to/tectonic` で変更できます。

## 共通の操作

対象ディレクトリ（`nla/` または `opt/`）で実行します。

```sh
make                    # assignment*.cpp を build/ にビルド
make run                # 未実行または更新されたプログラムを実行
make run-assignment1    # 課題1を毎回実行
make plot               # 保存済みデータなどから図を生成
make report             # report/build/main.pdf を生成
make clean              # build/ と report/build/ を削除
```

実験結果は `data/` に保存されます。`make run` は `build/.cache/` の印で実行済みかを判定し、ソースや実行ファイルが更新されるまで再実行しません。再実行すると該当する結果ファイルが上書きされるため、残したい結果は実行前に別途保存してください。

`make plot` と `make report` は実験プログラムを実行しません。図がない場合やデータを更新した場合は、`make plot` の後に `make report` を実行してください。`nla` ではどちらのコマンドでも集計ファイルを更新します。本文の数値や考察は自動更新されません。

`make clean` は元データ・図・本文・集計ファイルを残します。実行済みの印は消えるため、その後の `make run` は再実行になります。PDF生成時に不足する組版ファイルはTectonicが取得します。本文やデータを外部のコンパイルサービスへ送る処理はありません。
