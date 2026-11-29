import time

import duckdb

from data import data_dir

openfoodfactsDB_path = data_dir / "raw/openfoodfacts-products.jsonl.gz"
offDB_path = data_dir / "raw/off.db"

con = duckdb.connect(offDB_path)

# Optional: inspect how many threads DuckDB is using
t0 = time.perf_counter()
print(str(openfoodfactsDB_path))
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

print(f"Materialized in {time.perf_counter() - t0:.1f}s")
# db = duckdb.read_json(db_path, format="newline_delimited", ignore_errors=True)

# rel = duckdb.read_json(
#     db_path,
#     format="newline_delimited",
#     ignore_errors=True,
#     sample_size=-1,  # scan all rows for schema inference
#     maximum_object_size=16777216,  # increase if individual product lines are very large
# )
#
# print(rel.describe())

# con = duckdb.connect()
# con.sql(
#     f"SELECT * FROM read_json('{db_path}', format='newline_delimited', ignore_errors=True) LIMIT 3"
# ).show()
