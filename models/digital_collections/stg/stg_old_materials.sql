{# 古典籍の書誌。列名を付け、「||」区切りの値をリストに、日付を年に直す #}

select
    {{ ndl_item_id() }} as item_id,
    "タイトル" as title,
    "巻次又は部編番号" as volume,
    {{ ndl_list('"シリーズタイトル"') }} as series_titles,
    "版表示" as edition,
    {{ ndl_list('"著者"') }} as authors,
    {{ ndl_list('"出版者"') }} as publishers,
    "出版日" as published_text,
    "出版日（W3CDTF）" as published_w3cdtf,
    {{ ndl_year('"出版日（W3CDTF）"') }} as publication_year,
    "容量・大きさ" as extent,
    {{ ndl_list('"件名"') }} as subjects,
    {{ ndl_list('"コレクション"') }} as collections,
    "公開範囲" as availability,
    "権利区分" as rights_status,
    "権利区分注記" as rights_note,
    'https://dl.ndl.go.jp/pid/' || {{ ndl_item_id() }} as source_url
from {{ ref('raw_old_materials') }}
