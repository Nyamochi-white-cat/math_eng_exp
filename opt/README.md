# 最適化実験（opt）

`nla/` と同じく、C++・Eigen 3・gnuplot を使う実験用ディレクトリです。

## 構成

- `assignment*.cpp`: 課題ごとのプログラム（追加すると自動的にビルド対象になります）
- `build/`: 実行ファイルと実行済みキャッシュ（自動生成）
- `data/`: 実験結果（`assignment1_result.dat` など）
- `figure/`: 図（`assignment1.png` など）
- `main.gp`: gnuplot の描画設定と、今後追加する描画処理

## 使い方

C++20 対応のコンパイラ（既定は `clang++`）と Eigen 3 を使用します。図の作成には gnuplot が必要です。

`opt/` で次のコマンドを実行します。

```sh
make                    # assignment*.cpp を build/ にビルド
make run                # 未実行または更新されたプログラムを実行
make run-assignment1    # assignment1.cpp を追加した後、毎回直接実行
gnuplot main.gp         # main.gp に追加した描画処理を実行
make clean              # build/ と data/assignment*_*.dat を削除
```

初期状態では課題のソースと描画処理はありません。`make` と `make run` は何も実行せず正常終了します。課題を追加するときは `assignment1.cpp` などを作成し、実験結果を `data/` に保存してください。

Eigen の場所が異なる場合は、`make EIGEN3_INCLUDE=/usr/include/eigen3` のように指定できます。`make run` の実行済み判定はソースと実行ファイルの更新に基づきます。入力データなどを変更して再実行する場合は `make run-assignment1` を使ってください。`make clean` は図を削除しません。
