"""国立国会図書館件名標目表（NDLSH）を取り出す。

Web NDL Authorities の一括ダウンロード用ファイルの RDF を読み、件名標目ごとに 1 行の
NDJSON にする。TSV のファイルは、標目の種類（普通件名・地名・細目など）と米国議会図書館件名標目表
との対応の種類を持たず、出典の中の「;」と値の区切りの「;」も同じ文字なので使わない。

出力: data/subject_headings/headings.ndjson

取得元: https://id.ndl.go.jp/information/download/
"""

import json
import logging
import xml.etree.ElementTree as ET
import zipfile
from collections.abc import Iterator
from itertools import chain
from pathlib import Path

from shared.fetch import download, replacing

logger = logging.getLogger("pipelines")

URL = "https://id.ndl.go.jp/auth/data/download/ndlsh-rdf.zip"
USER_AGENT = "queria-build"
OUTPUT_DIR = Path("data/subject_headings")

RDF = "{http://www.w3.org/1999/02/22-rdf-syntax-ns#}"
RDFS = "{http://www.w3.org/2000/01/rdf-schema#}"
SKOS = "{http://www.w3.org/2004/02/skos/core#}"
XL = "{http://www.w3.org/2008/05/skos-xl#}"
DCT = "{http://purl.org/dc/terms/}"
NDL = "{http://ndl.go.jp/dcndl/terms/}"
LANG = "{http://www.w3.org/XML/1998/namespace}lang"

LINKS = ("broader", "narrower", "related", "relatedMatch", "closeMatch", "exactMatch")


def names(description: ET.Element) -> list[dict]:
    """1 つの見出しの名前とよみ。

    1 つの見出しに名前が 2 つ書かれているときは、よみがどちらのものか分からないので付けない。
    """
    forms = [e.text for e in description.findall(f"{XL}literalForm")]
    kana = [e.text for e in description.findall(f"{NDL}transcription") if e.get(LANG) == "ja-Kana"]
    return [{"name": form, "name_kana": kana[0] if kana and len(forms) == 1 else None} for form in forms]


def resources(concept: ET.Element, tag: str) -> list[str]:
    return [e.get(f"{RDF}resource") for e in concept.findall(tag)]


def texts(concept: ET.Element, tag: str) -> list[str]:
    return [e.text for e in concept.findall(tag)]


def heading(concept: ET.Element, labels: dict[str, list[dict]]) -> dict:
    def labelled(tag: str) -> list[dict]:
        return list(chain.from_iterable(labels[e.get(f"{RDF}nodeID")] for e in concept.findall(tag)))

    return {
        "uri": concept.get(f"{RDF}about"),
        "scheme": resources(concept, f"{SKOS}inScheme")[0],
        "label": concept.findtext(f"{RDFS}label"),
        "pref_labels": labelled(f"{XL}prefLabel"),
        "alt_labels": labelled(f"{XL}altLabel"),
        **{link: resources(concept, f"{SKOS}{link}") for link in LINKS},
        "notes": texts(concept, f"{SKOS}note"),
        "history_notes": texts(concept, f"{SKOS}historyNote"),
        "sources": texts(concept, f"{DCT}source"),
        "created": concept.findtext(f"{DCT}created"),
        "modified": concept.findtext(f"{DCT}modified"),
    }


def headings(root: ET.Element) -> Iterator[dict]:
    """1 ファイルの件名標目。見出しの名前は同じファイルの rdf:Description にある。"""
    labels = {e.get(f"{RDF}nodeID"): names(e) for e in root.iterfind(f"{RDF}Description")}
    return (heading(concept, labels) for concept in root.iterfind(f"{SKOS}Concept"))


def download_subject_headings() -> int:
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    archive = OUTPUT_DIR / "ndlsh-rdf.zip"
    download(URL, archive, user_agent=USER_AGENT)
    with zipfile.ZipFile(archive) as z:
        members = sorted(name for name in z.namelist() if name.endswith(".rdf"))
        rows = list(chain.from_iterable(headings(ET.fromstring(z.read(name))) for name in members))
    if not rows:
        raise RuntimeError(f"no headings in {URL}")
    with replacing(OUTPUT_DIR / "headings.ndjson") as partial:
        partial.write_text("".join(json.dumps(row, ensure_ascii=False) + "\n" for row in rows), encoding="utf-8")
    logger.info("  subject headings: %d", len(rows))
    return len(rows)
