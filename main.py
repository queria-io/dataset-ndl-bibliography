"""国立国会図書館の書誌のデータパイプライン。

1. ndl: 保存した ZIP を検査して TSV を取り出す
2. subject_headings: 件名標目表を取得する
3. dbt: dbt ビルド
"""

import logging

from dbt.cli.main import dbtRunner

from pipelines.ndl import extract_tsv
from pipelines.subject_headings import download_subject_headings

logging.basicConfig(level=logging.INFO, format="%(message)s")
logger = logging.getLogger("pipelines")


def dbt_build():
    dbt = dbtRunner()
    for command in (["deps"], ["build"], ["docs", "generate"]):
        result = dbt.invoke(command)
        if not result.success:
            raise SystemExit(f"dbt {' '.join(command)} failed")


def main():
    logger.info("1/3: ndl (デジタルコレクションの書誌)")
    logger.info("  %d files", extract_tsv())

    logger.info("2/3: subject_headings (件名標目表)")
    logger.info("  %d headings", download_subject_headings())

    logger.info("3/3: dbt build")
    dbt_build()


if __name__ == "__main__":
    main()
