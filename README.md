# 国立国会図書館の書誌

国立国会図書館デジタルコレクションの図書・古典籍・雑誌・博士論文・歴史的音源の書誌です。国立国会図書館の[オープンデータセット](https://www.ndl.go.jp/dlib/standards/opendataset)から作ります。今の収録は 2026 年 2 月 2 日時点の 2,967,385 件です。

## テーブル

| テーブル | 内容 | 件数 |
| --- | --- | ---: |
| `digital_collections.books` | 図書。タイトル・著者・出版者・出版年・ISBN・分類・件名 | 2,599,851 |
| `digital_collections.old_materials` | 古典籍。江戸時代以前の和漢書、古文書、絵図など | 121,030 |
| `digital_collections.periodicals` | 雑誌。1 行が 1 タイトルで、巻号ごとの行はありません | 15,258 |
| `digital_collections.dissertations` | 博士論文。授与した大学・学位・授与日 | 182,514 |
| `digital_collections.recordings` | 歴史的音源。主に SP レコード | 48,732 |

`item_id` は、すべてのテーブルを通して重複しません。資料のページは `source_url` で開けます。

## 使い方

件名に「料理」が付いた図書を、出版された年代ごとに数える:

```sql
SELECT publication_year // 10 * 10 AS decade, count(*) AS books
FROM ndl.digital_collections.books
WHERE list_contains(subjects, '料理')
GROUP BY decade
ORDER BY decade;
```

タイトルに「筑波」が入る図書のうち、インターネットで読めるものを並べる:

```sql
SELECT title, authors, publication_year, source_url
FROM ndl.digital_collections.books
WHERE title LIKE '%筑波%' AND availability = 'インターネット公開'
ORDER BY publication_year;
```

博士論文を大学ごとに数える:

```sql
SELECT university, count(*) AS dissertations
FROM ndl.digital_collections.dissertations
GROUP BY university
ORDER BY dissertations DESC
LIMIT 20;
```

## 注意

- 国立国会図書館がデジタル化した資料だけの書誌です。所蔵するすべての資料ではありません
- 件名と分類が付いていない資料があります。図書で件名があるのは 44% で、1930 年代までの図書では 1 割未満です。件名で年代を比べると、戦前が少なく見えます
- 出版年が分からない資料と、世紀や時代までしか分からない資料の `publication_year` は空です。元の表記は `published_text` と `published_w3cdtf` にあります

## 出典と利用条件

[国立国会図書館オープンデータセット](https://www.ndl.go.jp/dlib/standards/opendataset)の「国立国会図書館デジタルコレクション書誌情報」を加工しています。書誌はパブリックドメインで、営利・非営利を問わず手続きなしで使えます。書誌から開ける画像と音声は含みません。それぞれの資料の利用条件に従ってください。
