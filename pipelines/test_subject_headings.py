import xml.etree.ElementTree as ET

from pipelines.subject_headings import headings

RDF = """<rdf:RDF
  xmlns:rdf="http://www.w3.org/1999/02/22-rdf-syntax-ns#"
  xmlns:rdfs="http://www.w3.org/2000/01/rdf-schema#"
  xmlns:skos="http://www.w3.org/2004/02/skos/core#"
  xmlns:xl="http://www.w3.org/2008/05/skos-xl#"
  xmlns:ndl="http://ndl.go.jp/dcndl/terms/"
  xmlns:dct="http://purl.org/dc/terms/">
  <skos:Concept rdf:about="http://id.ndl.go.jp/auth/ndlsh/001">
    <dct:modified>2020-01-02T03:04:05</dct:modified>
    <dct:created>2020-01-01</dct:created>
    <xl:prefLabel rdf:nodeID="n001"/>
    <rdfs:label>洋上風力発電</rdfs:label>
    <xl:altLabel rdf:nodeID="n001-2"/>
    <xl:altLabel rdf:nodeID="n001-3"/>
    <skos:broader rdf:resource="http://id.ndl.go.jp/auth/ndlsh/002"/>
    <dct:source>風力発電の本 / 国立国会図書館 [著] ; 国立国会図書館 [訳]</dct:source>
    <skos:inScheme rdf:resource="http://id.ndl.go.jp/auth#topicalTerms"/>
  </skos:Concept>
  <rdf:Description rdf:nodeID="n001">
    <xl:literalForm>洋上風力発電</xl:literalForm>
    <ndl:transcription xml:lang="ja-Kana">ヨウジョウ フウリョク ハツデン</ndl:transcription>
    <ndl:transcription xml:lang="ja-Latn">Yojo furyoku hatsuden</ndl:transcription>
  </rdf:Description>
  <rdf:Description rdf:nodeID="n001-2">
    <xl:literalForm>Offshore wind power plants</xl:literalForm>
  </rdf:Description>
  <rdf:Description rdf:nodeID="n001-3">
    <xl:literalForm>海上風力</xl:literalForm>
    <xl:literalForm>洋上風力</xl:literalForm>
    <ndl:transcription xml:lang="ja-Kana">ヨウジョウ フウリョク</ndl:transcription>
  </rdf:Description>
</rdf:RDF>"""


def test_heading():
    (row,) = headings(ET.fromstring(RDF))
    assert row["uri"] == "http://id.ndl.go.jp/auth/ndlsh/001"
    assert row["pref_labels"] == [{"name": "洋上風力発電", "name_kana": "ヨウジョウ フウリョク ハツデン"}]
    assert row["broader"] == ["http://id.ndl.go.jp/auth/ndlsh/002"]
    # 出典の中の「;」では分けない
    assert row["sources"] == ["風力発電の本 / 国立国会図書館 [著] ; 国立国会図書館 [訳]"]


def test_alt_labels():
    (row,) = headings(ET.fromstring(RDF))
    assert row["alt_labels"] == [
        {"name": "Offshore wind power plants", "name_kana": None},
        # 名前が 2 つある見出しは 2 行に分け、よみは付けない
        {"name": "海上風力", "name_kana": None},
        {"name": "洋上風力", "name_kana": None},
    ]
