{# 歴史的音源の書誌。列名を付け、「||」区切りの値をリストに、日付を年に直す #}

select
    {{ ndl_item_id() }} as item_id,
    {{ ndl_text('"タイトル"') }} as title,
    {{ ndl_list('"著者"') }} as creators,
    "出版者" as label,
    "出版日（W3CDTF）" as published_w3cdtf,
    {{ ndl_year('"出版日（W3CDTF）"') }} as publication_year,
    {{ ndl_list('"商品番号"') }} as catalog_numbers,
    {{ ndl_list('"歴史的音源ジャンル"') }} as genres,
    "公開範囲" as availability,
    "権利区分" as rights_status,
    'https://dl.ndl.go.jp/pid/' || {{ ndl_item_id() }} as source_url
from {{ ref('raw_recordings') }}
