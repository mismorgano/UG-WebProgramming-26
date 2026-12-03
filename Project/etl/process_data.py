import time

import duckdb

from data import data_dir


def create_database():
    """
    Create Database from certain columns of the full database.
    """

    openfoodfactsDB_path = (
        data_dir / "raw/openfoodfacts-products.jsonl.gz"
    )  # original database
    offDB_path = data_dir / "raw/off.db"  # new database

    con = duckdb.connect(offDB_path)

    con.execute(
        """
        CREATE OR REPLACE TABLE products AS
            SELECT
                code,
                product_name,
                brands,
                categories_tags,
                nutriscore_grade,
                ecoscore_grade,
                countries_tags,
                last_modified_t
            FROM read_json(
                ?,
                format = 'newline_delimited',
                ignore_errors = true,
                maximum_object_size = 33554432,
                columns = {
                    'code': 'VARCHAR',
                    'product_name': 'VARCHAR',
                    'brands': 'VARCHAR',
                    'categories_tags': 'VARCHAR[]',
                    'nutriscore_grade': 'VARCHAR',
                    'ecoscore_grade': 'VARCHAR',
                    'countries_tags': 'VARCHAR[]',
                    'last_modified_t': 'BIGINT'
                }
            )
            WHERE code IS NOT NULL;
        """,
        [str(openfoodfactsDB_path)],
    )


if __name__ == "__main__":
    t0 = time.perf_counter()
    create_database()
    print(f"Materialized in {time.perf_counter() - t0:.1f}s")
