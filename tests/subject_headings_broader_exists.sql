-- 上位語は、必ず件名標目の表にある。無い行を返す
select heading_id, related_heading_id
from {{ ref('subject_headings_relations') }}
where relation = '上位語' and related_name is null
