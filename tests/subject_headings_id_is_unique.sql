-- 同じ件名の ID が 2 行以上あれば返す
select heading_id
from {{ ref('subject_headings_headings') }}
group by heading_id
having count(*) > 1
