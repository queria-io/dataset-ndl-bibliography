-- 資料の番号は空でなく、重複しない
select item_id, count(*) as rows
from {{ ref('digital_collections_old_materials') }}
group by item_id
having count(*) > 1 or item_id is null or item_id = ''
