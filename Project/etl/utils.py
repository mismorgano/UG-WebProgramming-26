import os
from pathlib import Path
from urllib.parse import urlparse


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


def create_file_path(dir: Path, data_url: str):
    """
    Ensures the filename of the file to be downloaded from it's url
    Args:
        dir (Path): The directory when the file will be downloaded
        data_url (str): The url of the file to be downloaded
    """
    raw_dir = dir / "raw"
    raw_dir.mkdir(parents=True, exist_ok=True)  # Ensure directory exists

    file_path = create_filename(raw_dir, data_url)
    return file_path


def create_filename(dir: Path, data_url: str):
    """
    Gives the filename of the file to be downloaded from it's url
    Args:
        dir (Path): The directory when the file will be downloaded
        data_url (str): The url of the file to be downloaded
    """
    filename = os.path.basename(urlparse(data_url).path)
    file_path = os.path.join(dir, filename)
    return file_path
