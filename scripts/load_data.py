"""
load_data.py
Loads the AdventureWorks CSV files into a SQLite database for analysis.
Handles tab-separated formatting, currency text, and date text cleanup.
"""

import pandas as pd
import sqlite3
import os

# ---- Paths ----
RAW_DIR = os.path.join("data", "raw")
DB_PATH = os.path.join("database", "adventureworks.db")

# ---- Helper functions ----

def clean_currency(series):
    """Convert '$1,234.56' style strings into floats."""
    return (
        series.astype(str)
        .str.replace("$", "", regex=False)
        .str.replace(",", "", regex=False)
        .astype(float)
    )


def clean_date(series):
    """Convert 'Friday, August 25, 2017' style strings into datetime."""
    return pd.to_datetime(series, format="%A, %B %d, %Y", errors="coerce")


# ---- Load each CSV ----

def load_product():
    df = pd.read_csv(os.path.join(RAW_DIR, "Product.csv"), sep="\t")
    df["Standard Cost"] = clean_currency(df["Standard Cost"])
    return df


def load_region():
    return pd.read_csv(os.path.join(RAW_DIR, "Region.csv"), sep="\t")


def load_reseller():
    return pd.read_csv(os.path.join(RAW_DIR, "Reseller.csv"), sep="\t")


def load_sales():
    df = pd.read_csv(os.path.join(RAW_DIR, "Sales.csv"), sep="\t")
    df["OrderDate"] = clean_date(df["OrderDate"])
    df["Unit Price"] = clean_currency(df["Unit Price"])
    df["Sales"] = clean_currency(df["Sales"])
    df["Cost"] = clean_currency(df["Cost"])
    return df


def load_salesperson():
    return pd.read_csv(os.path.join(RAW_DIR, "Salesperson.csv"), sep="\t")


def load_salesperson_region():
    return pd.read_csv(os.path.join(RAW_DIR, "SalespersonRegion.csv"), sep="\t")


def load_targets():
    df = pd.read_csv(os.path.join(RAW_DIR, "Targets.csv"), sep="\t")
    df["Target"] = clean_currency(df["Target"])
    df["TargetMonth"] = clean_date(df["TargetMonth"])
    return df


# ---- Main ----

def main():
    os.makedirs("database", exist_ok=True)

    print("Loading CSVs...")
    product = load_product()
    region = load_region()
    reseller = load_reseller()
    sales = load_sales()
    salesperson = load_salesperson()
    salesperson_region = load_salesperson_region()
    targets = load_targets()

    print("Connecting to SQLite database...")
    conn = sqlite3.connect(DB_PATH)

    print("Writing tables...")
    product.to_sql("Product", conn, if_exists="replace", index=False)
    region.to_sql("Region", conn, if_exists="replace", index=False)
    reseller.to_sql("Reseller", conn, if_exists="replace", index=False)
    sales.to_sql("Sales", conn, if_exists="replace", index=False)
    salesperson.to_sql("Salesperson", conn, if_exists="replace", index=False)
    salesperson_region.to_sql("SalespersonRegion", conn, if_exists="replace", index=False)
    targets.to_sql("Targets", conn, if_exists="replace", index=False)

    conn.commit()

    print("\nRow counts:")
    for table in ["Product", "Region", "Reseller", "Sales", "Salesperson", "SalespersonRegion", "Targets"]:
        count = conn.execute(f"SELECT COUNT(*) FROM {table}").fetchone()[0]
        print(f"  {table}: {count} rows")

    conn.close()
    print(f"\nDone. Database created at {DB_PATH}")


if __name__ == "__main__":
    main()