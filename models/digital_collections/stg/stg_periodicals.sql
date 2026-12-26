{# 雑誌の書誌。列名を付け、「||」区切りの値をリストに、日付を年に直す #}

select
    {{ ndl_item_id() }} as item_id,
    {{ ndl_text('"タイトル"') }} as title,
    {{ ndl_list('"シリーズタイトル"') }} as series_titles,
    {{ ndl_text('"版表示"') }} as edition,
    {{ ndl_list('"著者"') }} as authors,
    {{ ndl_list('"出版者"') }} as publishers,
    {{ ndl_text('"出版日"') }} as published_text,
    "出版日（W3CDTF）" as published_w3cdtf,
    {{ ndl_start_year('"出版日（W3CDTF）"', '"出版日"') }} as start_year,
    {{ ndl_end_year('"出版日（W3CDTF）"', '"出版日"') }} as end_year,
    {{ ndl_list('"識別子（ISSN）"') }} as issns,
    {{ ndl_text('"容量・大きさ"') }} as extent,
    {{ ndl_list('"分類（NDLC）"') }} as ndlc_codes,
    "公開範囲" as availability,
    "権利区分" as rights_status,
    'https://dl.ndl.go.jp/pid/' || {{ ndl_item_id() }} as source_url
from {{ ref('raw_periodicals') }}
