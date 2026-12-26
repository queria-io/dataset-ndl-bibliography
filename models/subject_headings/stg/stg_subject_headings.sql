{# 件名標目。URI から ID と分類記号を取り出し、種類と日付を読める値にする #}

select
    split_part(uri, '/', -1) as heading_id,
    label as name,
    pref_labels[1].name_kana as name_kana,
    case split_part(scheme, '#', 2)
        when 'topicalTerms' then '普通件名'
        when 'geographicNames' then '地名'
        when 'corporateNames' then '団体名'
        when 'generalSubdivision' then '一般細目'
        when 'formSubdivision' then '形式細目'
        else error('unknown scheme: ' || scheme)
    end as kind,
    alt_labels,
    list_transform(broader, lambda u: split_part(u, '/', -1)) as broader,
    list_transform(narrower, lambda u: split_part(u, '/', -1)) as narrower,
    list_transform(related, lambda u: split_part(u, '/', -1)) as related,
    {{ ndl_class_codes('ndc10') }} as ndc10_codes,
    {{ ndl_class_codes('ndc9') }} as ndc9_codes,
    {{ ndl_class_codes('ndlc') }} as ndlc_codes,
    exactMatch as exact_match,
    closeMatch as close_match,
    notes,
    history_notes,
    sources,
    created::date as created_date,
    modified::timestamp as updated_at,
    replace(uri, 'http://', 'https://') as source_url
from {{ ref('raw_subject_headings') }}
