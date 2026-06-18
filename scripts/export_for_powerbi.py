"""
export_for_powerbi.py
Exports analysis-ready tables from the SQLite database into CSVs
that Power BI Desktop can import directly.

Usage:
    python scripts/export_for_powerbi.py
"""

import sqlite3
import pandas as pd
import os

DB_PATH = os.path.join("database", "adventureworks.db")
OUT_DIR = os.path.join("data", "processed")


RISK_TIER_PRODUCT_SQL = """
WITH product_totals AS (
    SELECT
        p.ProductKey,
        p.Product,
        p.Category,
        p.Subcategory,
        ROUND(SUM(s.Sales), 2) AS total_revenue,
        ROUND(SUM(s.Sales - s.Cost), 2) AS total_profit
    FROM Sales s
    JOIN Product p ON s.ProductKey = p.ProductKey
    GROUP BY p.ProductKey, p.Product, p.Category, p.Subcategory
),
ranked AS (
    SELECT
        *,
        SUM(CASE WHEN total_profit > 0 THEN total_profit ELSE 0 END) OVER () AS grand_total_profit,
        SUM(CASE WHEN total_profit > 0 THEN total_profit ELSE 0 END)
            OVER (ORDER BY total_profit DESC) AS running_total_profit
    FROM product_totals
)
SELECT
    ProductKey,
    Product,
    Category,
    Subcategory,
    total_revenue,
    total_profit,
    CASE
        WHEN total_profit <= 0 THEN 'Loss-Making'
        WHEN total_revenue > 0 AND (total_profit * 1.0 / total_revenue) < 0.05 THEN 'Low-Profit'
        WHEN running_total_profit <= 0.8 * grand_total_profit THEN 'Star'
        ELSE 'Core'
    END AS risk_tier
FROM ranked
ORDER BY total_profit DESC;
"""

RISK_TIER_RESELLER_SQL = """
WITH reseller_totals AS (
    SELECT
        r.ResellerKey,
        r.Reseller,
        r.[Business Type],
        r.[Country-Region],
        ROUND(SUM(s.Sales), 2) AS total_revenue,
        ROUND(SUM(s.Sales - s.Cost), 2) AS total_profit
    FROM Sales s
    JOIN Reseller r ON s.ResellerKey = r.ResellerKey
    GROUP BY r.ResellerKey, r.Reseller, r.[Business Type], r.[Country-Region]
),
ranked AS (
    SELECT
        *,
        SUM(CASE WHEN total_profit > 0 THEN total_profit ELSE 0 END) OVER () AS grand_total_profit,
        SUM(CASE WHEN total_profit > 0 THEN total_profit ELSE 0 END)
            OVER (ORDER BY total_profit DESC) AS running_total_profit
    FROM reseller_totals
)
SELECT
    ResellerKey,
    Reseller,
    [Business Type] AS BusinessType,
    [Country-Region] AS CountryRegion,
    total_revenue,
    total_profit,
    CASE
        WHEN total_profit <= 0 THEN 'Loss-Making'
        WHEN total_revenue > 0 AND (total_profit * 1.0 / total_revenue) < 0.05 THEN 'Low-Profit'
        WHEN running_total_profit <= 0.8 * grand_total_profit THEN 'Star'
        ELSE 'Core'
    END AS risk_tier
FROM ranked
ORDER BY total_profit DESC;
"""

MONTHLY_TREND_SQL = """
SELECT
    strftime('%Y-%m', OrderDate) AS year_month,
    ROUND(SUM(Sales), 2) AS total_revenue,
    ROUND(SUM(Sales - Cost), 2) AS total_profit
FROM Sales
GROUP BY year_month
ORDER BY year_month;
"""


def main():
    os.makedirs(OUT_DIR, exist_ok=True)
    conn = sqlite3.connect(DB_PATH)

    print("Exporting product risk tiers...")
    product_risk = pd.read_sql_query(RISK_TIER_PRODUCT_SQL, conn)
    product_risk.to_csv(os.path.join(OUT_DIR, "product_risk_tiers.csv"), index=False)
    print(f"  -> {len(product_risk)} rows saved")

    print("Exporting reseller risk tiers...")
    reseller_risk = pd.read_sql_query(RISK_TIER_RESELLER_SQL, conn)
    reseller_risk.to_csv(os.path.join(OUT_DIR, "reseller_risk_tiers.csv"), index=False)
    print(f"  -> {len(reseller_risk)} rows saved")

    print("Exporting monthly revenue/profit trend...")
    monthly = pd.read_sql_query(MONTHLY_TREND_SQL, conn)
    monthly.to_csv(os.path.join(OUT_DIR, "monthly_trend.csv"), index=False)
    print(f"  -> {len(monthly)} rows saved")

    conn.close()
    print(f"\nAll exports saved to {OUT_DIR}/")


if __name__ == "__main__":
    main()