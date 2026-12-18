#!/usr/bin/env python3
"""Run sql/sqlite/02_analysis.sqlite.sql against build/pizza_sales.db and print
every result, so the analysis queries can be checked against the dashboard.

Usage (from the repo root, after scripts/build_sqlite_db.py):
    python scripts/run_sql_check.py
"""
from pathlib import Path
import re
import sqlite3

ROOT = Path(__file__).resolve().parent.parent
DB = ROOT / "build" / "pizza_sales.db"
SQL = ROOT / "sql" / "sqlite" / "02_analysis.sqlite.sql"


def statements(text):
    """Return [(title, sql)] - block comments stripped, split on ';'."""
    titles = re.findall(r"/\*\s*(\d+\.\s*.*?)\s*\*/", text, flags=re.S)
    body = re.sub(r"/\*.*?\*/", "", text, flags=re.S)
    body = re.sub(r"--[^\n]*", "", body)
    queries = [q.strip() for q in body.split(";") if q.strip()]
    out = []
    for i, q in enumerate(queries):
        title = " ".join(titles[i].split()) if i < len(titles) else ""
        out.append((title, q))
    return out


def main():
    if not DB.exists():
        raise SystemExit(f"{DB} not found - run scripts/build_sqlite_db.py first")
    con = sqlite3.connect(DB)
    for i, (title, sql) in enumerate(statements(SQL.read_text(encoding="utf-8")), start=1):
        cur = con.execute(sql)
        cols = [d[0] for d in cur.description]
        rows = cur.fetchall()
        print(f"\n=== {title}" if title else f"\n=== query {i}")
        print(" | ".join(cols))
        for row in rows[:12]:
            print(" | ".join("" if v is None else str(v) for v in row))
        if len(rows) > 12:
            print(f"... ({len(rows)} rows total)")
    con.close()


if __name__ == "__main__":
    main()
