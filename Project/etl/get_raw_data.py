import logging
import os
import urllib.request
from pathlib import Path
from urllib.parse import urlparse

from data import data_dir, data_url

# configure logging
logging.basicConfig(level=logging.INFO, format="%(levelname)s: %(message)s")
logger = logging.getLogger(__name__)


def download_save_zip(url: str, file_path: Path):
    """
    Download a ZIP file from a given URL and return its content in memory.

    Args:
        url (str): The URL pointing to the ZIP file.

    Returns:
        BytesIO: In-memory binary stream containing the ZIP data.
    """
    logger.info(f"Starting download from {url}")

    filename, _ = urllib.request.urlretrieve(url=url, filename=file_path)

    logger.info(f"Download completed saved to {filename}")
    logger.info(f"Total {os.path.getsize(filename=filename)} bytes")


def main():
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

        filename = os.path.basename(urlparse(data_url).path)
        file_path = os.path.join(raw_dir, filename)

        download_save_zip(data_url, Path(file_path))

        logger.info("=== Dataset preparation finished successfully ===")
        logger.info(f"Data available at: {raw_dir}")

    except Exception:
        logger.exception("An error occurred: ")


if __name__ == "__main__":
    main()
