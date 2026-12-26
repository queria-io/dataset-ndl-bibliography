{# 件名標目（pipelines/subject_headings.py が書いた NDJSON）。取得したままの形 #}

select *
from read_json('data/subject_headings/headings.ndjson', format = 'newline_delimited', columns = {
    uri: 'VARCHAR',
    scheme: 'VARCHAR',
    label: 'VARCHAR',
    pref_labels: 'STRUCT(name VARCHAR, name_kana VARCHAR)[]',
    alt_labels: 'STRUCT(name VARCHAR, name_kana VARCHAR)[]',
    broader: 'VARCHAR[]',
    narrower: 'VARCHAR[]',
    related: 'VARCHAR[]',
    relatedMatch: 'VARCHAR[]',
    closeMatch: 'VARCHAR[]',
    exactMatch: 'VARCHAR[]',
    notes: 'VARCHAR[]',
    history_notes: 'VARCHAR[]',
    sources: 'VARCHAR[]',
    created: 'VARCHAR',
    modified: 'VARCHAR'
})
