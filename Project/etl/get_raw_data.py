import argparse
import logging
import os
import urllib.request
from pathlib import Path
from urllib.parse import urlparse

from data import data_dir, data_urls

# configure logging
logging.basicConfig(level=logging.INFO, format="%(levelname)s: %(message)s")
logger = logging.getLogger(__name__)


def select_correct_url(data_urls: list[str], format: str):
    """
    Select the correct url given the format required-

    Args:
        data_urls (list[str]): The list of urls which contain the static file.
        format (str): The data format we want to download and save.
    """
    extension_format = f".{format}"
    for url in data_urls:
        if extension_format in url or format in url:
            return url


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

        raw_dir = data_dir / "raw"
        raw_dir.mkdir(parents=True, exist_ok=True)  # Ensure directory exists

        if (res := select_correct_url(data_urls, args.format)) is not None:
            data_url = res

            filename = os.path.basename(urlparse(data_url).path)
            file_path = os.path.join(raw_dir, filename)

            download_save(data_url, Path(file_path))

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

    # print(select_correct_url(data_urls, args.format))
    main(args)
