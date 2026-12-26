{# 雑誌の書誌。1 行が 1 点 #}

select * from {{ ref('stg_periodicals') }}
order by title, item_id
