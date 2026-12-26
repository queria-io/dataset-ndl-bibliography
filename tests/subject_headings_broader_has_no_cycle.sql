-- 上位語をたどって自分に戻る件名があれば返す
with recursive ancestors as (
    select heading_id, related_heading_id as ancestor_id
    from {{ ref('subject_headings_relations') }}
    where relation = '上位語'
    union
    select ancestors.heading_id, relations.related_heading_id
    from ancestors
    join {{ ref('subject_headings_relations') }} as relations
        on relations.heading_id = ancestors.ancestor_id and relations.relation = '上位語'
)

select heading_id
from ancestors
where heading_id = ancestor_id
