{# 博士論文の書誌。列名を付け、「||」区切りの値をリストに、日付を年に直す #}

select
    {{ ndl_item_id() }} as item_id,
    {{ ndl_text('"タイトル"') }} as title,
    {{ ndl_list('"著者"') }} as authors,
    split_part("博士授与大学名", '||', 1) as university,
    "博士論文報告番号" as dissertation_number,
    "博士学位分野名" as degree,
    "博士授与日" as degree_awarded_text,
    {{ ndl_japanese_date('"博士授与日"') }} as degree_awarded_date,
    "出版日（W3CDTF）" as published_w3cdtf,
    {{ ndl_year('"出版日（W3CDTF）"') }} as publication_year,
    "公開範囲" as availability,
    "権利区分" as rights_status,
    'https://dl.ndl.go.jp/pid/' || {{ ndl_item_id() }} as source_url
from {{ ref('raw_dissertations') }}
