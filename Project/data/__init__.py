from pathlib import Path

data_urls = [
    "https://static.openfoodfacts.org/data/openfoodfacts-products.jsonl.gz",
    "https://static.openfoodfacts.org/data/openfoodfacts-mongodbdump.gz",
    "https://huggingface.co/datasets/openfoodfacts/product-database/resolve/main/food.parquet?download=true",
    "https://static.openfoodfacts.org/data/en.openfoodfacts.org.products.csv.gz",
]
data_dir = Path("./data")
