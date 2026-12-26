-- 年が分からない資料に付く 0 や 1000 と、先の年が残っていない
with years as (
    select item_id, publication_year from {{ ref('digital_collections_books') }}
    union all
    select item_id, publication_year from {{ ref('digital_collections_old_materials') }}
    union all
    select item_id, start_year from {{ ref('digital_collections_periodicals') }}
    union all
    select item_id, publication_year from {{ ref('digital_collections_dissertations') }}
    union all
    select item_id, publication_year from {{ ref('digital_collections_recordings') }}
)

select * from years
where publication_year in (0, 1000) or publication_year > year(current_date)
