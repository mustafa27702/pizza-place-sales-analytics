#!/usr/bin/env python3
"""Build a SQLite copy of the pizza sales database from the cleaned .xlsx files.

This exists so the SQL in this repo can be executed, not just read. SQL Server
is what the project used; this script rebuilds the same four tables (same keys,
same checks) in SQLite from the files in data/, so anyone can run the queries
with nothing installed but Python.

Usage (from the repo root):
    python scripts/build_sqlite_db.py
    python scripts/run_sql_check.py

Output: build/pizza_sales.db (created if missing).
"""
from pathlib import Path
import sqlite3

import pandas as pd

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "data"
BUILD = ROOT / "build"
DB = BUILD / "pizza_sales.db"

TABLES = {
    # table name: (file, columns in file order, date columns to normalise)
    "pizza_types": ("pizza_types_cleaned.xlsx", ["pizza_type_id", "name", "category", "ingredients"], []),
    "pizzas": ("pizzas_cleaned.xlsx", ["pizza_id", "pizza_type_id", "size", "price"], []),
    "orders": ("orders_cleaned.xlsx", ["order_id", "date", "time"], ["date"]),
    "order_details": ("order_details_cleaned.xlsx", ["order_details_id", "order_id", "pizza_id", "quantity"], []),
}


def load_frame(filename, columns, date_columns):
    df = pd.read_excel(DATA / filename)
    df = df[columns].copy()
    for col in date_columns:
        df[col] = pd.to_datetime(df[col]).dt.strftime("%Y-%m-%d")
    # times come back from Excel as strings or datetimes depending on the file
    if "time" in df.columns:
        df["time"] = df["time"].astype(str).str.slice(0, 8)
    return df


def main():
    BUILD.mkdir(exist_ok=True)
    if DB.exists():
        DB.unlink()

    schema = (ROOT / "sql" / "sqlite" / "01_schema.sqlite.sql").read_text(encoding="utf-8")
    con = sqlite3.connect(DB)
    con.execute("PRAGMA foreign_keys = ON")
    con.executescript(schema)

    for table, (filename, columns, date_columns) in TABLES.items():
        df = load_frame(filename, columns, date_columns)
        placeholders = ", ".join("?" for _ in columns)
        quoted = ", ".join(f'"{c}"' for c in columns)
        con.executemany(
            f"INSERT INTO {table} ({quoted}) VALUES ({placeholders})",
            df.itertuples(index=False, name=None),
        )
        print(f"{table:14s} {len(df):6d} rows")

    violations = con.execute("PRAGMA foreign_key_check").fetchall()
    con.commit()
    counts = {
        t: con.execute(f"SELECT COUNT(*) FROM {t}").fetchone()[0]
        for t in TABLES
    }
    con.close()

    print(f"\ndatabase: {DB}")
    print(f"rows in db: {counts}")
    print(f"foreign key violations: {len(violations)}")
    if violations:
        raise SystemExit("foreign keys do not hold - fix the data before using this")


if __name__ == "__main__":
    main()
