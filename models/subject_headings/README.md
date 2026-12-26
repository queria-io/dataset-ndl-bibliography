# 件名標目表

[国立国会図書館件名標目表（NDLSH）](https://id.ndl.go.jp/information/download/)を 4 つのテーブルにしたスキーマです。件名標目は、本が何について書かれているかを表すために図書館が決めた言葉です。言葉どうしの上下関係、同義語、分類記号が付いています。

| テーブル | 内容 |
| --- | --- |
| `subject_headings.headings` | 件名標目。よみ・種類・日本十進分類法などの記号 |
| `subject_headings.synonyms` | 同義語 |
| `subject_headings.relations` | 上位語・下位語・関連語 |
| `subject_headings.external_ids` | 米国議会図書館件名標目表などの ID |

## 使い方

ある言葉より意味の狭い件名を、下までたどる:

```sql
WITH RECURSIVE narrower AS (
    SELECT heading_id, name, name AS path
    FROM ndl.subject_headings.headings
    WHERE name = 'エネルギー'
    UNION ALL
    SELECT r.heading_id, r.name, n.path || ' → ' || r.name
    FROM narrower AS n
    JOIN ndl.subject_headings.relations AS r
        ON r.related_heading_id = n.heading_id AND r.relation = '上位語'
)
SELECT path FROM narrower ORDER BY path;
```

同義語も含めて件名を探す:

```sql
SELECT DISTINCT h.heading_id, h.name
FROM ndl.subject_headings.headings AS h
LEFT JOIN ndl.subject_headings.synonyms AS s USING (heading_id)
WHERE h.name = '海上風力発電' OR s.name = '海上風力発電';
```

日本十進分類法の記号から件名を探す:

```sql
SELECT name, ndc10_codes
FROM ndl.subject_headings.headings
WHERE list_contains(ndc10_codes, '543.6');
```

## 出典と利用条件

[Web NDL Authorities](https://id.ndl.go.jp/auth/ndla/)（国立国会図書館）から取得したデータを加工しています。申請なしで、営利の目的にも利用できます。このデータを使った成果物を公表するときは、Web NDL Authorities から取得したデータであることを明示してください（[利用条件](https://id.ndl.go.jp/information/use/)）。
