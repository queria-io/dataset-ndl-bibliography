{# 件名標目どうしの関係。上位語・下位語・関連語を、配布元の記載のまま 1 行ずつにする #}

with relations as (
    select heading_id, '上位語' as relation, unnest(broader) as related_heading_id
    from {{ ref('stg_subject_headings') }}
    union all
    select heading_id, '下位語', unnest(narrower)
    from {{ ref('stg_subject_headings') }}
    union all
    select heading_id, '関連語', unnest(related)
    from {{ ref('stg_subject_headings') }}
)

select
    relations.heading_id,
    headings.name,
    relations.relation,
    relations.related_heading_id,
    related.name as related_name
from relations
join {{ ref('stg_subject_headings') }} as headings on headings.heading_id = relations.heading_id
left join {{ ref('stg_subject_headings') }} as related on related.heading_id = relations.related_heading_id
order by relations.heading_id, relations.relation, relations.related_heading_id
