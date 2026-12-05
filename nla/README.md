# 数値線形代数（nla）

ディレクトリ構成とコマンドは[共通の使い方](../README.md)を参照してください。すべて `nla/` で実行します。ビルドの共通ルールは `../common.mk`、レポートの共通設定は `../templates/report_preamble.tex` にあります。

- `src/assignment1.cpp`・`src/assignment2.cpp`・`src/assignment4.cpp`〜`src/assignment7.cpp`: 各数値解法の実装（課題3は比較・導出のため独立したソースなし）
- `data/assignment番号_次数.dat`: 保存した実験結果
- `results.py`: 保存済みデータの検証と集計（Python標準ライブラリのみ使用）
- `report/generated/`: 集計表・作図用データ・入力ファイルのハッシュ
- `main.gp`: 集計スクリプトを実行し、課題1〜7の図を作成
- `figure/assignment1.png`〜`assignment7.png`: レポートに使用する図
- `report/main.tex`: レポート本文
- `report/build/main.pdf`: 組版したPDF

## 集計結果の扱い

`make plot` は集計と作図を、`make report` は集計とPDF生成を行います。どちらも実験を再実行しません。集計だけを更新する場合は `python3 results.py` を実行します。

`report/generated/` の主な内容は次のとおりです。

- `summary.json`: 各指標の中央値・最小値・最大値と集計件数
- `task*_points.dat`・`task*_summary.dat`: 各試行の評価量と作図用の集計値
- `inputs.json`: 元データのSHA-256と集計方法
- `tables.tex`: 本文が読み込む集計表の定義

精度・時間の集計には有効な出力を用います。課題6は打切り試行を区別し、未完了データは試行0からの連続した範囲だけを受け付けます。課題4の反復回数は保存値の `iter + 1`、時間は元データのマイクロ秒をミリ秒に換算します。課題7は途中の収束状態と反復回数が保存されていないため、有効出力数と収束件数を区別します。

データを変更したときは `make plot` で図と集計を更新し、本文中の数値・件数・考察を確認してから `make report` を実行してください。コード抜粋と全文は `\lstinputlisting` でソースを直接取り込むため、ソース変更時は本文の説明と抜粋範囲も確認してください。
