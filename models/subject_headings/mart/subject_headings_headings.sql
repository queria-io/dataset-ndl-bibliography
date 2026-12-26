{# 件名標目。1 行が 1 件名 #}

select
    heading_id,
    name,
    name_kana,
    kind,
    ndc10_codes,
    ndc9_codes,
    ndlc_codes,
    notes,
    sources,
    history_notes,
    created_date,
    updated_at,
    source_url
from {{ ref('stg_subject_headings') }}
order by heading_id
