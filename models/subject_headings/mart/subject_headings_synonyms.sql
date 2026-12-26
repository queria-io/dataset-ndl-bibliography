{# 件名標目の同義語。1 行が 1 つの件名の 1 つの同義語 #}

with synonyms as (
    select heading_id, unnest(alt_labels, recursive := true)
    from {{ ref('stg_subject_headings') }}
)

select distinct heading_id, name, name_kana
from synonyms
order by heading_id, name, name_kana
