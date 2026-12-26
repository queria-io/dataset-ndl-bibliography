-- 読んだ行の数が、reference/files.csv の行数と一致する
with expected as (
    select split_part(name, '_', 3) as kind, sum(rows)::bigint as expected_rows
    from read_csv('reference/files.csv', header = true)
    group by kind
),

actual as (
    select 't' as kind, count(*) as actual_rows from {{ ref('digital_collections_books') }}
    union all
    select 'k', count(*) from {{ ref('digital_collections_old_materials') }}
    union all
    select 'z', count(*) from {{ ref('digital_collections_periodicals') }}
    union all
    select 'h', count(*) from {{ ref('digital_collections_dissertations') }}
    union all
    select 'r', count(*) from {{ ref('digital_collections_recordings') }}
)

select * from expected full join actual using (kind)
where expected_rows is distinct from actual_rows
