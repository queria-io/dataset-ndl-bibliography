{# 件名標目と、ほかの件名標目表の ID の対応。VIAF の URL は国立国会図書館の ID から作った検索用のもので、VIAF の ID を含まないので入れない #}

with matches as (
    select heading_id, '完全一致' as match_type, unnest(exact_match) as uri
    from {{ ref('stg_subject_headings') }}
    union all
    select heading_id, '近似', unnest(close_match)
    from {{ ref('stg_subject_headings') }}
)

select distinct
    heading_id,
    case
        when contains(uri, '//id.loc.gov/authorities/subjects/') then 'lcsh'
        when contains(uri, '//id.loc.gov/authorities/names/') then 'lcnaf'
        when contains(uri, '//id.ndl.go.jp/auth/bsh4/') then 'bsh4'
        else error('unknown uri: ' || uri)
    end as id_type,
    split_part(uri, '/', -1) as id_value,
    match_type,
    uri
from matches
where not contains(uri, '//viaf.org/')
order by heading_id, id_type, id_value
