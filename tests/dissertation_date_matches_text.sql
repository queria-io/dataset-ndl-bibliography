-- 「年月日」の表記があるのに日付にできない博士論文が、100 件に 1 件より多くない
select count(*) filter (degree_awarded_date is null) as unread, count(*) as rows
from {{ ref('digital_collections_dissertations') }}
where degree_awarded_text like '%年%月%日%'
having unread * 100 > rows
