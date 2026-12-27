# 国立国会図書館の書誌と件名標目表

国立国会図書館デジタルコレクションの図書・古典籍・雑誌・博士論文・歴史的音源の書誌です。国立国会図書館の[オープンデータセット](https://www.ndl.go.jp/dlib/standards/opendataset)から作ります。今の収録は 2026 年 2 月 2 日時点の 2,967,385 件です。本の主題を表す言葉をまとめた国立国会図書館件名標目表も入っています。件名標目表は、ビルドした日の配布ファイルの内容です。

## テーブル

| テーブル | 内容 | 件数 |
| --- | --- | ---: |
| `digital_collections.books` | 図書。タイトル・著者・出版者・出版年・ISBN・分類・件名 | 2,599,851 |
| `digital_collections.old_materials` | 古典籍。江戸時代以前の和漢書、古文書、絵図など | 121,030 |
| `digital_collections.periodicals` | 雑誌。1 行が 1 タイトルで、巻号ごとの行はありません | 15,258 |
| `digital_collections.dissertations` | 博士論文。授与した大学・学位・授与日 | 182,514 |
| `digital_collections.recordings` | 歴史的音源。主に SP レコード | 48,732 |
| `subject_headings.headings` | 件名標目。よみ・種類・日本十進分類法などの記号 | 約 2.1 万 |
| `subject_headings.synonyms` | 件名標目の同義語 | 約 3.6 万 |
| `subject_headings.relations` | 件名標目の上位語・下位語・関連語 | 約 5.6 万 |
| `subject_headings.external_ids` | 件名標目に対応する、米国議会図書館件名標目表などの ID | 約 2.3 万 |

`item_id` は、デジタルコレクションのすべてのテーブルを通して重複しません。資料のページは `source_url` で開けます。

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

博士論文の大学を、[Wikidata](https://queria.io/datasets/queria/wikidata) の日本語名と別名を使って、[OpenAlex](https://queria.io/datasets/queria/openalex) の研究機関と結合する:

```sql
WITH universities AS (
    SELECT university, count(*) AS dissertations
    FROM ndl.digital_collections.dissertations
    GROUP BY university
)
SELECT
    i.ror_id,
    i.name,
    list(DISTINCT u.university) AS names_in_ndl,
    sum(u.dissertations) AS dissertations,
    any_value(i.works_count) AS works_count
FROM universities AS u
JOIN wikidata.items.labels AS l
    ON l.text = u.university AND l.language = 'ja' AND l.kind IN ('label', 'alias')
JOIN wikidata.items.external_ids AS e
    ON e.id = l.id AND e.property = 'P6782' AND e.rank <> 'deprecated'
JOIN openalex.organizations.institutions AS i ON i.ror_id = e.value
GROUP BY i.ror_id, i.name
ORDER BY dissertations DESC;
```

`ror_id` は研究機関の国際的な ID（ROR）です。改称した大学と、「慶応」「慶應」のような字の違いは、今の大学にまとまります。2026 年 12 月の時点で、大学 322 種類のうち 285 種類、博士論文の 97% が結合できます。残りの多くは、東京帝国大学や富山医科薬科大学のような、制度の変更や統合でなくなった大学です。

「エネルギー」と、それより意味の狭い件名が付いた図書を、件名ごとに数える:

```sql
WITH RECURSIVE narrower AS (
    SELECT heading_id, name
    FROM ndl.subject_headings.headings
    WHERE name = 'エネルギー'
    UNION
    SELECT r.heading_id, r.name
    FROM narrower AS n
    JOIN ndl.subject_headings.relations AS r
        ON r.related_heading_id = n.heading_id AND r.relation = '上位語'
)
SELECT n.name, count(DISTINCT b.item_id) AS books
FROM (SELECT item_id, unnest(subjects) AS subject FROM ndl.digital_collections.books) AS b
JOIN narrower AS n ON n.name = split_part(b.subject, '--', 1)
GROUP BY n.name
ORDER BY books DESC;
```

図書の件名には「陸軍--日本」のように細目が付くものがあります。細目を付けたままだと件名標目と結合できない件名が多いので、`split_part` で「--」より前だけを使います。

件名標目表の使い方は、[件名標目表のガイド](models/subject_headings/README.md)にあります。

## 注意

- 国立国会図書館がデジタル化した資料だけの書誌です。所蔵するすべての資料ではありません
- 件名と分類が付いていない資料があります。図書で件名があるのは 44% で、1930 年代までの図書では 1 割未満です。件名で年代を比べると、戦前が少なく見えます
- 出版年が分からない資料と、世紀や時代までしか分からない資料の `publication_year` は空です。元の表記は `published_text` と `published_w3cdtf` にあります

## 出典と利用条件

[国立国会図書館オープンデータセット](https://www.ndl.go.jp/dlib/standards/opendataset)の「国立国会図書館デジタルコレクション書誌情報」を加工しています。書誌はパブリックドメインで、営利・非営利を問わず手続きなしで使えます。書誌から開ける画像と音声は含みません。それぞれの資料の利用条件に従ってください。

件名標目表（`subject_headings`）は、[Web NDL Authorities](https://id.ndl.go.jp/auth/ndla/)（国立国会図書館）から取得したデータを加工しています。申請なしで、営利の目的にも使えます。このデータを使った成果物を公表するときは、Web NDL Authorities から取得したデータであることを明示してください（[利用条件](https://id.ndl.go.jp/information/use/)）。

## ライセンス

このリポジトリのコードのライセンスは [MIT](LICENSE.md) です。データには適用されません。データの利用条件は、出典の説明を確認してください。
