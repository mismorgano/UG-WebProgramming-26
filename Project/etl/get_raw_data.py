import argparse
import logging
import os
import urllib.request
from pathlib import Path

from data import data_dir, data_urls

from .utils import create_file_path, select_correct_url

# configure logging
logging.basicConfig(level=logging.INFO, format="%(levelname)s: %(message)s")
logger = logging.getLogger(__name__)


def download_save(url: str, file_path: Path):
    """
    Download the file from a given URL and saves its content on disk.

    Args:
        url (str): The URL pointing to the ZIP file.
        file_path (Path): The Path to where save the file on disk

    Returns:
        None
    """
    logger.info(f"Starting download from {url}")

    filename, _ = urllib.request.urlretrieve(url=url, filename=file_path)

    logger.info(f"Download completed saved to {filename}")
    logger.info(f"Total {os.path.getsize(filename)} bytes")


def main(args):
    """
    Main execution flow:
    1. Download dataset ZIP.
    2. Extract to 'data_dir/raw'.
    3. Flatten directory structure.
    """
    try:
        logger.info("=== Dataset preparation started ===")

        if (data_url := select_correct_url(data_urls, args.format)) is not None:
            file_path = create_file_path(data_dir, data_url)

            # download_save(data_url, Path(file_path))
            print(file_path)

            logger.info("=== Dataset preparation finished successfully ===")
            logger.info(f"Data available at: {file_path}")
        else:
            logger.error("=== An error occurred.")

    except Exception:
        logger.exception("An error occurred: ")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(
        prog="DData",
        description="Download the correct database based on the data format.",
    )
    parser.add_argument(
        "format",
        help="the format we want to download.",
        type=str,
        choices=["mongodb", "csv", "jsonl", "parquet"],
    )
    args = parser.parse_args()

    main(args)
