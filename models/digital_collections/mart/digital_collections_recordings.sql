{# 歴史的音源の書誌。1 行が 1 点 #}

select * from {{ ref('stg_recordings') }}
order by publication_year, item_id
