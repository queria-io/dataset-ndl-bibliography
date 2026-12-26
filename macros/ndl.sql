{# 「||」で区切られた複数の値をリストにする #}
{% macro ndl_list(column) -%}
list_filter(list_transform(string_split({{ column }}, '||'), lambda x: trim(x, ' 　')), lambda x: x <> '')
{%- endmacro %}

{# 前後の空白（全角を含む）を除く #}
{% macro ndl_text(column) -%}
trim({{ column }}, ' 　')
{%- endmacro %}

{# W3CDTF の日付から n 番目の年を取り出す。年が 4 桁でない値と、年が分からない資料に付く 0000・1000 は NULL #}
{% macro ndl_year(column, n=1) -%}
nullif(nullif(try_cast(nullif(regexp_extract(split_part({{ column }}, '||', {{ n }}), '^\[?(\d{4})(?:\D|$)', 1), '') as integer), 0), 1000)
{%- endmacro %}

{# 出版年。「[19--]」や「[江戸後期]」のように年の数字が無い表記に、1900 や 1800 のような 100 年単位の年が付いているときは NULL #}
{% macro ndl_publication_year(column, written) -%}
case
    when {{ ndl_year(column) }} % 100 = 0
        and ({{ written }} like '%--%' or not regexp_matches({{ written }}, '[0-9０-９一二三四五六七八九十]|元年')) then null
    else {{ ndl_year(column) }}
end
{%- endmacro %}

{# 創刊年が分からない雑誌か。「[19--]-1964」と、2 つ目の年が無い「[194-]-1949」。最初の年は最終号の年を指す #}
{% macro ndl_start_unknown(column, written) -%}
coalesce(
    regexp_matches({{ written }}, '^[\[〔]?\d{2}--[\]〕]?-')
    or (regexp_matches({{ written }}, '^[\[〔]?\d{3}-[\]〕]?-') and {{ ndl_year(column, 2) }} is null),
    false
)
{%- endmacro %}

{# 雑誌の創刊年 #}
{% macro ndl_start_year(column, written) -%}
case when not {{ ndl_start_unknown(column, written) }} then {{ ndl_year(column) }} end
{%- endmacro %}

{# 雑誌の最終号の年 #}
{% macro ndl_end_year(column, written) -%}
coalesce(
    {{ ndl_year(column, 2) }},
    case
        when {{ ndl_start_unknown(column, written) }} and regexp_matches({{ written }}, '-[\[〔]?\d{4}[\]〕]?$')
            then {{ ndl_year(column) }}
    end
)
{%- endmacro %}

{# 「平成9年3月24日」の形の和暦を日付にする。日までそろわない値は NULL #}
{% macro ndl_japanese_date(column) -%}
{%- set pattern = "'^(明治|大正|昭和|平成|令和)(元|\\d{1,2})年(\\d{1,2})月(\\d{1,2})日'" -%}
try_cast(
    (
        case regexp_extract({{ column }}, {{ pattern }}, 1)
            when '明治' then 1867 when '大正' then 1911 when '昭和' then 1925 when '平成' then 1988 when '令和' then 2018
        end
        + try_cast(replace(regexp_extract({{ column }}, {{ pattern }}, 2), '元', '1') as integer)
    )
    || '-' || lpad(regexp_extract({{ column }}, {{ pattern }}, 3), 2, '0')
    || '-' || lpad(regexp_extract({{ column }}, {{ pattern }}, 4), 2, '0') as date
)
{%- endmacro %}

{# 資料の番号。info:ndljp/pid/ の後ろの数字 #}
{% macro ndl_item_id() -%}
regexp_extract("永続的識別子", '^info:ndljp/pid/(\d+)$', 1)
{%- endmacro %}

{% macro ndl_read(kind) -%}
{# 値の中の引用符は文字として読む #}
select *
from read_csv(
    'data/ndl/tsv/dataset_*_{{ kind }}_*.tsv',
    delim = '\t', header = true, quote = '', escape = '', all_varchar = true, union_by_name = true
)
{%- endmacro %}
