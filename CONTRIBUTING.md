# ビルドと更新

データセットの概要は [README.md](README.md) にあります。ここにはこのリポジトリでデータセットをビルド・更新する手順を書きます。

## ファイルの保存

デジタルコレクションの ZIP は、プログラムで取得すると空のファイルが返ります。ブラウザで[オープンデータセットのページ](https://www.ndl.go.jp/dlib/standards/opendataset)を開き、「tsv形式（zip）」のファイルを 1 つずつ保存して `data/ndl/zip/` に置きます。続けて何個も押すと途中で止まるので、前の保存が終わってから次を押します。

`reference/files.csv` に、ファイルごとのバイト数・SHA-256・行数があります。`main.py` は、ファイルがすべてそろい SHA-256 が一致するときだけ先へ進みます。新しいファイルが公開されたら、`reference/files.csv` と、README.md・`datapackage.json` の時点を直します。

件名標目表は `pipelines/subject_headings.py` がビルドのたびに取得します。配布ファイルは毎日更新されます。

## ビルド

手元でビルドして公開します。GitHub Actions は検査だけを行います。

```bash
git clone https://github.com/queria-io/dataset-shared.git shared  # 更新は git -C shared pull
uv sync
FDL_CREATE=public scripts/build.sh   # fdl clone → python main.py → fdl commit
```

公開せずに手元で確かめるときは、次を実行します。`target/ndl.duckdb` にできます。

```bash
uv run python -c "from pipelines.ndl import extract_tsv; extract_tsv()"
uv run python -c "from pipelines.subject_headings import download_subject_headings; download_subject_headings()"
uv run dbt build --profiles-dir ci
```
