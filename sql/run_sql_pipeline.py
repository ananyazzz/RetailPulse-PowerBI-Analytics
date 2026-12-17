#!/usr/bin/env python3
"""
RetailPulse SQL Pipeline Runner
Loads raw 'Sample - Superstore.csv' into SQLite, executes the Star Schema SQL script,
exports cleaned Star Schema CSVs to data/cleaned/, and runs analytical verification queries.
"""
import csv
import os
import sqlite3
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent.parent
RAW_CSV = BASE_DIR / "Sample - Superstore.csv"
DB_PATH = BASE_DIR / "data" / "retailpulse.db"
CLEANED_DIR = BASE_DIR / "data" / "cleaned"
SQL_SCHEMA = BASE_DIR / "sql" / "01_data_cleaning_and_star_schema.sql"
SQL_ANALYTICS = BASE_DIR / "sql" / "02_business_analytics_queries.sql"


def load_raw_csv(conn: sqlite3.Connection) -> int:
    conn.execute("DROP TABLE IF EXISTS raw_superstore;")
    conn.execute(
        """
        CREATE TABLE raw_superstore (
            row_id TEXT, order_id TEXT, order_date TEXT, ship_date TEXT,
            ship_mode TEXT, customer_id TEXT, customer_name TEXT, segment TEXT,
            country TEXT, city TEXT, state TEXT, postal_code TEXT, region TEXT,
            product_id TEXT, category TEXT, sub_category TEXT, product_name TEXT,
            sales TEXT, quantity TEXT, discount TEXT, profit TEXT
        );
        """
    )
    with RAW_CSV.open("r", encoding="latin1", newline="") as f:
        reader = csv.reader(f)
        header = next(reader)
        assert len(header) == 21, f"Expected 21 columns, got {len(header)}"
        rows = list(reader)
    conn.executemany(
        f"INSERT INTO raw_superstore VALUES ({','.join(['?'] * 21)})",
        rows,
    )
    conn.commit()
    return len(rows)


def export_table(conn: sqlite3.Connection, table_name: str, out_path: Path) -> int:
    cur = conn.execute(f"SELECT * FROM {table_name}")
    cols = [d[0] for d in cur.description]
    rows = cur.fetchall()
    with out_path.open("w", encoding="utf-8", newline="") as f:
        writer = csv.writer(f)
        writer.writerow(cols)
        writer.writerows(rows)
    return len(rows)


def main() -> None:
    DB_PATH.parent.mkdir(parents=True, exist_ok=True)
    CLEANED_DIR.mkdir(parents=True, exist_ok=True)
    if DB_PATH.exists():
        DB_PATH.unlink()

    conn = sqlite3.connect(DB_PATH)
    try:
        raw_count = load_raw_csv(conn)
        print(f"Loaded {raw_count} raw rows into raw_superstore.")

        schema_sql = SQL_SCHEMA.read_text(encoding="utf-8")
        conn.executescript(schema_sql)
        conn.commit()
        print("Executed 01_data_cleaning_and_star_schema.sql successfully.")

        tables = [
            "fact_sales",
            "dim_date",
            "dim_customers",
            "dim_products",
            "dim_geography",
            "data_quality_audit",
        ]
        for t in tables:
            cnt = export_table(conn, t, CLEANED_DIR / f"{t}.csv")
            print(f"Exported {t}.csv -> {cnt} rows")

        print("\n=== Data Quality Audit ===")
        for row in conn.execute("SELECT check_name, issue_count, resolution FROM data_quality_audit"):
            print(f"- {row[0]}: {row[1]} | {row[2]}")

        print("\n=== Clean Star Schema Summary ===")
        summary = conn.execute(
            """
            SELECT
                COUNT(*) AS lines,
                COUNT(DISTINCT order_id) AS orders,
                COUNT(DISTINCT customer_id) AS customers,
                ROUND(SUM(sales), 2) AS sales,
                ROUND(SUM(profit), 2) AS profit,
                ROUND(SUM(profit) * 100.0 / SUM(sales), 2) AS margin_pct
            FROM fact_sales
            """
        ).fetchone()
        print(
            f"Lines={summary[0]}, Orders={summary[1]}, Customers={summary[2]}, "
            f"Sales=${summary[3]:,.2f}, Profit=${summary[4]:,.2f}, Margin={summary[5]}%"
        )
    finally:
        conn.close()


if __name__ == "__main__":
    main()
