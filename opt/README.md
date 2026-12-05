# 連続最適化（opt）

ディレクトリ構成とコマンドは[共通の使い方](../README.md)を参照してください。すべて `opt/` で実行します。ビルドの共通ルールは `../common.mk`、レポートの共通設定は `../templates/report_preamble.tex` にあります。

- `src/assignment1.cpp`〜`src/assignment6.cpp`: 零点探索、停留点・最小点探索、二次計画問題
- `data/assignment*.dat`: 各課題で保存した実験結果（課題3は標準出力のみ）
- `main.gp`: 課題1の関数のグラフを作成
- `figure/assignment1.png`: レポートに使用する図
- `report/main.tex`: レポート本文
- `report/build/main.pdf`: 組版したPDF

C++20とEigen 3に加え、課題6ではOSQPを使用します。現在のMakefileではOSQPのヘッダを `/opt/homebrew/include/osqp`、ライブラリを `/opt/homebrew/lib` から読み込みます。

`make plot` は関数から図を描き、実験結果を再計算しません。レポートにはソースの抜粋と全文を `\lstinputlisting` で直接取り込むため、ソースを編集したときは本文の説明と抜粋範囲も確認してください。
