"""国立国会図書館のオープンデータセットの ZIP を検査し、TSV を取り出す。

ZIP は人がブラウザで保存して data/ndl/zip/ に置く。reference/files.csv にある
ファイルがすべてそろい、SHA-256 が一致しなければ止まる。
"""

import csv
import hashlib
import shutil
import zipfile
from pathlib import Path

FILES = Path("reference/files.csv")
ZIP_DIR = Path("data/ndl/zip")
TSV_DIR = Path("data/ndl/tsv")


def expected_files(path: Path = FILES) -> dict[str, str]:
    """ファイル名と SHA-256"""
    with path.open(encoding="utf-8", newline="") as f:
        return {row["name"]: row["sha256"] for row in csv.DictReader(f)}


def problems(expected: dict[str, str], zip_dir: Path = ZIP_DIR) -> list[str]:
    """足りないファイルと、中身の違うファイル"""

    def problem(name: str, sha256: str) -> str | None:
        path = zip_dir / name
        if not path.exists():
            return f"{name}: {zip_dir} にありません"
        if hashlib.sha256(path.read_bytes()).hexdigest() != sha256:
            return f"{name}: SHA-256 が {FILES} と違います"
        return None

    return [p for name, sha256 in expected.items() if (p := problem(name, sha256))]


def extract_tsv(zip_dir: Path = ZIP_DIR, tsv_dir: Path = TSV_DIR) -> int:
    """検査した ZIP から TSV を取り出し、ファイルの数を返す"""
    expected = expected_files()
    if found := problems(expected, zip_dir):
        raise SystemExit("\n".join(found))
    shutil.rmtree(tsv_dir, ignore_errors=True)
    tsv_dir.mkdir(parents=True)
    for name in expected:
        with zipfile.ZipFile(zip_dir / name) as archive:
            (member,) = archive.namelist()
            with archive.open(member) as source, (tsv_dir / Path(name).with_suffix(".tsv")).open("wb") as target:
                shutil.copyfileobj(source, target)
    return len(expected)
