import gzip
import json
import urllib.request

import duckdb

from data import data_dir


def description():
    offDB_path = data_dir / "raw/off.db"

    con = duckdb.connect(offDB_path)

    # 1. Inspect schema & row count
    con.sql("DESCRIBE products").show()
    con.sql("SELECT COUNT(*) AS total_products FROM products").show()

    con.close()


def get_unique_rows():
    raw_gz = "../data/raw/openfoodfacts-products.jsonl.gz"
    openfoodfactsDB_path = data_dir / "raw/openfoodfacts-products.jsonl.gz"

    # 1. If DuckDB returned a `json` column of type MAP(VARCHAR, JSON),
    #    list distinct keys across the first 5,000 rows:
    rows = duckdb.execute(
        """
        SELECT DISTINCT unnest(map_keys(json)) AS key_name
        FROM read_json(
            ?,
            format = 'newline_delimited',
            ignore_errors = true,
            maximum_object_size = 33554432
        )
        LIMIT 5000
        """,
        [str(openfoodfactsDB_path)],
    ).fetchall()
    keys = [row[0] for row in rows]

    filename = "columns.txt"
    with open(filename, mode="w") as f:
        f.writelines(f"{key}\n" for key in keys)
    print(*keys, sep="\n")


def get_country_info():
    openfoodfactsDB_path = data_dir / "raw/openfoodfacts-products.jsonl.gz"
    columns = [
        "countries_tags",
        "main_countries_tags",
        "removed_countries_tags",
        "countries_imported",
        "countries",
        "added_countries_tags",
        "countries_lc",
        "countries_hierarchy",
        "countries_debug_tags",
        "countries_beforescanbot",
    ]
    # con = duckdb.connect(openfoodfactsDB_path)
    for column in columns:
        rows = duckdb.execute(
            """
            SELECT DISTINCT ? FROM read_json(
                ?,
                format = 'newline_delimited',
                ignore_errors = true,
                maximum_object_size = 33554432
            )
            """,
            [column, str(openfoodfactsDB_path)],
        ).fetchall()
        for row in rows:
            print(row)


def get_distinct_countries():
    openfoodfactsDB_path = data_dir / "raw/openfoodfacts-products.jsonl.gz"
    con = duckdb.connect()
    distinct_countries = con.execute(
        """
        SELECT DISTINCT countries
        FROM read_json(
            ?,
            format = 'newline_delimited',
            ignore_errors = true,
            maximum_object_size = 33554432,
            columns = {'countries': 'VARCHAR'}
        )
        WHERE countries IS NOT NULL
        ORDER BY countries
        """,
        [str(openfoodfactsDB_path)],
    ).fetchall()
    for row in distinct_countries:
        print(row)


def simple_http_request():
    url = "https://world.openfoodfacts.org/api/v3.4/attribute_groups"

    headers = {"Content-Type": "application/json"}
    data = json.dumps({"key": "value"}).encode("utf-8")

    req = urllib.request.Request(url, data=data, headers=headers, method="GET")

    with urllib.request.urlopen(req) as response:
        print(response.status)
        raw_json = gzip.decompress(response.read()).decode()
        parsed = json.loads(raw_json)
        print(json.dumps(parsed, indent=4))

if __name__ == "__main__":
    #     openfoodfactsDB_path = data_dir / "raw/openfoodfacts-products.jsonl.gz"
    #     con = duckdb.connect()
    #     rel = con.execute(
    #         """
    #         SELECT *
    #         FROM read_json(
    #             ?,
    #             format = 'newline_delimited',
    #             ignore_errors = true,
    #             maximum_object_size = 33554432,
    #             columns = {'countries': 'VARCHAR'}
    #         )
    #         LIMIT 1
    #         """,
    #         [str(openfoodfactsDB_path)],
    #     ).fetchall()
    #
    #     print(rel)

    description()
#     response = requests.request("GET", url, headers = {
#       "User-Agent": ""
#     })
#
#     print(response.text)
#
