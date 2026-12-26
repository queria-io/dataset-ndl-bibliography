{# 図書の書誌。列名を付け、「||」区切りの値をリストに、日付を年に直す #}

select
    {{ ndl_item_id() }} as item_id,
    {{ ndl_text('"タイトル"') }} as title,
    {{ ndl_text('"巻次又は部編番号"') }} as volume,
    {{ ndl_list('"シリーズタイトル"') }} as series_titles,
    {{ ndl_text('"版表示"') }} as edition,
    {{ ndl_list('"著者"') }} as authors,
    {{ ndl_list('"出版者"') }} as publishers,
    {{ ndl_text('"出版日"') }} as published_text,
    "出版日（W3CDTF）" as published_w3cdtf,
    {{ ndl_publication_year('"出版日（W3CDTF）"', '"出版日"') }} as publication_year,
    {{ ndl_list('"識別子（ISBN）"') }} as isbns,
    {{ ndl_text('"容量・大きさ"') }} as extent,
    {{ ndl_list('"分類（NDC）"') }} as ndc_codes,
    {{ ndl_list('"分類（NDC8）"') }} as ndc8_codes,
    {{ ndl_list('"分類（NDC9）"') }} as ndc9_codes,
    {{ ndl_list('"分類（NDLC）"') }} as ndlc_codes,
    {{ ndl_list('"件名（NDLSH）"') }} as subjects,
    "公開範囲" as availability,
    "権利区分" as rights_status,
    "権利区分注記" as rights_note,
    'https://dl.ndl.go.jp/pid/' || {{ ndl_item_id() }} as source_url
from {{ ref('raw_books') }}
