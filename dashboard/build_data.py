#!/usr/bin/env python3
"""Regenerates dashboard/data.js from data/retailpulse.db."""
import json
import sqlite3
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent.parent
DB_PATH = BASE_DIR / "data" / "retailpulse.db"
OUT_PATH = BASE_DIR / "dashboard" / "data.js"


def main() -> None:
    conn = sqlite3.connect(DB_PATH)
    conn.row_factory = sqlite3.Row
    try:
        customers = [
            dict(r)
            for r in conn.execute(
                "SELECT customer_id, customer_name, segment, total_orders, lifetime_sales, lifetime_profit, recency_days, customer_tier FROM dim_customers ORDER BY customer_id"
            )
        ]
        cust_map = {c["customer_id"]: i for i, c in enumerate(customers)}

        products = [
            dict(r)
            for r in conn.execute(
                "SELECT product_key, product_id, product_name, category, sub_category FROM dim_products ORDER BY product_key"
            )
        ]
        prod_map = {p["product_key"]: i for i, p in enumerate(products)}

        geos = [
            dict(r)
            for r in conn.execute(
                "SELECT geo_key, region, state, city, postal_code FROM dim_geography ORDER BY geo_key"
            )
        ]
        geo_map = {g["geo_key"]: i for i, g in enumerate(geos)}

        ship_modes = ["Standard Class", "Second Class", "First Class", "Same Day"]
        ship_map = {s: i for i, s in enumerate(ship_modes)}

        orders_raw = [
            r[0] for r in conn.execute("SELECT DISTINCT order_id FROM fact_sales ORDER BY order_id")
        ]
        order_map = {o: i for i, o in enumerate(orders_raw)}

        facts = []
        for r in conn.execute(
            """
            SELECT f.order_id, d.year, d.month_num, f.customer_id, f.product_key, f.geo_key,
                   f.ship_mode, f.ship_days, f.sales, f.quantity, f.discount, f.profit, f.estimated_cost
            FROM fact_sales f
            JOIN dim_date d ON f.order_date_key = d.date_key
            """
        ):
            facts.append(
                [
                    order_map[r["order_id"]],
                    r["year"],
                    r["month_num"],
                    cust_map[r["customer_id"]],
                    prod_map[r["product_key"]],
                    geo_map[r["geo_key"]],
                    ship_map[r["ship_mode"]],
                    r["ship_days"],
                    round(r["sales"], 4),
                    r["quantity"],
                    round(r["discount"], 4),
                    round(r["profit"], 4),
                    round(r["estimated_cost"], 4),
                ]
            )

        audit = [
            dict(r)
            for r in conn.execute(
                "SELECT check_name, issue_count, resolution FROM data_quality_audit"
            )
        ]

        payload = {
            "customers": [
                [
                    c["customer_id"],
                    c["customer_name"],
                    c["segment"],
                    c["total_orders"],
                    c["lifetime_sales"],
                    c["lifetime_profit"],
                    c["recency_days"],
                    c["customer_tier"],
                ]
                for c in customers
            ],
            "products": [
                [p["product_id"], p["product_name"], p["category"], p["sub_category"]]
                for p in products
            ],
            "geos": [[g["region"], g["state"], g["city"], g["postal_code"]] for g in geos],
            "shipModes": ship_modes,
            "facts": facts,
            "audit": audit,
        }

        OUT_PATH.write_text(
            "window.RETAILPULSE_DATA = " + json.dumps(payload, separators=(",", ":")) + ";",
            encoding="utf-8",
        )
        print(f"Generated {OUT_PATH} ({OUT_PATH.stat().st_size} bytes, {len(facts)} fact rows).")
    finally:
        conn.close()


if __name__ == "__main__":
    main()
