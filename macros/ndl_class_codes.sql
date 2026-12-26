{# 分類の URI の並び（relatedMatch）から、指定した分類表（ndc10・ndc9・ndlc）の記号を取り出す #}
{% macro ndl_class_codes(scheme) -%}
list_sort(list_distinct(list_transform(
    list_filter(relatedMatch, lambda u: contains(u, '/class/{{ scheme }}/')),
    lambda u: split_part(u, '/class/{{ scheme }}/', 2)
)))
{%- endmacro %}
