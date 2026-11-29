import argparse
from pathlib import Path

import duckdb

# Common ANSI color codes
RED = "\033[31m"
GREEN = "\033[32m"
YELLOW = "\033[33m"
BLUE = "\033[34m"
BOLD = "\033[1m"
RESET = "\033[0m"


class SimpleSqlRepl:
    def __init__(self, file: Path, prompt=">>>") -> None:
        self.con = duckdb.connect(file)
        self.prompt = prompt

    def execute_SQL(self, sql: str) -> duckdb.DuckDBPyRelation:
        results = self.con.sql(sql)
        return results

    def repl(self, prompt=">>>") -> None:
        print(f"{BLUE}{prompt}{RESET}", end=" ")
        while SQL_QUERY := input():
            rows = self.execute_SQL(SQL_QUERY)
            rows.show()
            print(f"{BLUE}{prompt}{RESET}", end=" ")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(
        prog="Simple SQL REPL", description="A simple SQL REPL for a DUCK database."
    )
    parser.add_argument("file", help="the path to the DUCK database.")
    args = parser.parse_args()
    filepath = args.file

    repl = SimpleSqlRepl(file=filepath)
    repl.repl()
