{# 博士論文の書誌。1 行が 1 点 #}

select * from {{ ref('stg_dissertations') }}
order by university, degree_awarded_date, item_id
