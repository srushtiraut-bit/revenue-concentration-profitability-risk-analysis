# Revenue Concentration & Profitability Risk Analysis

> **SQL · Python · Power BI** — End-to-end analytics pipeline diagnosing revenue concentration and profit erosion risk using the Adventure Works sales dataset.

---

## Project Summary

Despite generating **$77.5M in revenue**, this business operates at a razor-thin **1.3% profit margin** — and this project explains exactly why.

Using Pareto (80/20) concentration analysis and a custom 4-tier risk classification system, this project identifies which products and resellers are carrying the business, which are draining it, and what that means for the company's financial resilience.

**Key findings:**
- 29.3% of products drive 80% of total revenue
- 29.1% of resellers drive 80% of total revenue
- **33.5% of products are operating at a net loss**
- **51.3% of resellers are net unprofitable** (worst single reseller: -$54,346)
- Profit is more concentrated than revenue — fewer products carry the profit pool than the revenue pool

---

## Tech Stack

| Layer | Tools |
|---|---|
| Data Ingestion & Cleaning | Python (Pandas) |
| Database | SQLite (`sqlite3`) |
| Analysis | SQL (CTEs, Window Functions, CASE classification) |
| Export | Python (Pandas → CSV) |
| Visualization | Power BI Desktop |
| Environment | VS Code, Windows |

---

## Project Structure

```
revenue-concentration-analysis/
│
├── data/
│   ├── raw/                        # Original Adventure Works CSVs (7 files)
│   └── processed/                  # Cleaned, analysis-ready exports for Power BI
│       ├── product_risk_tiers.csv
│       ├── reseller_risk_tiers.csv
│       └── monthly_trend.csv
│
├── database/
│   └── adventureworks.db           # SQLite database (loaded from raw CSVs)
│
├── sql/
│   ├── 01_sanity_check.sql         # Data validation & row counts
│   ├── 02_pareto_analysis.sql      # Product Pareto (revenue + profit)
│   ├── 03_segment_analysis.sql     # Reseller Pareto (revenue + profit)
│   └── 04_risk_flags.sql           # 4-tier risk classification
│
├── scripts/
│   ├── load_data.py                # Loads & cleans raw CSVs into SQLite
│   ├── run_sql.py                  # Utility to run any .sql file from terminal
│   └── export_for_powerbi.py       # Exports classified data as CSVs for Power BI
│
├── powerbi/
│   └── revenue_dashboard.pbix      # Power BI Desktop dashboard file
│
├── outputs/
│   └── charts/                     # Dashboard screenshots for README
│
├── README.md
└── requirements.txt
```

---

## Dataset

**Adventure Works** — Microsoft's sample sales dataset, widely used for analytics training and BI projects.

| Table | Rows | Description |
|---|---|---|
| Sales | 57,851 | Core fact table — orders, revenue, cost |
| Product | 397 | Product catalog with category/subcategory |
| Reseller | 632 | Business customers (resellers) |
| Region | 10 | Sales territories |
| Salesperson | 18 | Sales staff |
| SalespersonRegion | 39 | Territory assignments |
| Targets | 809 | Monthly sales targets |

**Date range:** July 2017 – May 2020 (35 months)

> **Note:** Raw files are tab-separated despite `.csv` extension, and currency/date columns use text formatting (e.g. `"$1,234.56"`, `"Friday, August 25, 2017"`). The `load_data.py` script handles all of this during ingestion.

---

## How to Run

### Prerequisites
- Python 3.10+
- Power BI Desktop (free, Windows only)

### Setup

```bash
# 1. Clone the repo
git clone https://github.com/srushtiraut-bit/revenue-concentration-profitability-risk-analysis.git
cd revenue-concentration-profitability-risk-analysis

# 2. Install dependencies
pip install -r requirements.txt

# 3. Load raw CSVs into SQLite database
python scripts/load_data.py

# 4. Run SQL analysis (optional — to inspect results in terminal)
python scripts/run_sql.py sql/01_sanity_check.sql
python scripts/run_sql.py sql/02_pareto_analysis.sql
python scripts/run_sql.py sql/03_segment_analysis.sql
python scripts/run_sql.py sql/04_risk_flags.sql

# 5. Export processed data for Power BI
python scripts/export_for_powerbi.py
```

Then open `powerbi/revenue_dashboard.pbix` in Power BI Desktop to view the dashboard.

---

## Analysis Breakdown

### 1. Data Validation (`01_sanity_check.sql`)
Confirms data integrity before analysis:
- Zero orphan rows (all sales correctly reference a valid product and reseller)
- 57,851 sales transactions across 35 months
- Total revenue: $77,548,570 | Total profit: $999,495 | **Margin: 1.3%**

### 2. Product Pareto Analysis (`02_pareto_analysis.sql`)
Ranks all 397 products by revenue and profit with cumulative percentages using SQL window functions.

**Findings:**
- **98 of 334 products (29.3%)** generate 80% of total revenue
- **66 of 222 profitable products (29.7%)** generate 80% of total positive profit
- **112 products (33.5%)** are net loss-making, with the worst single product losing **$192,333**
- Mountain Bikes and Road Bikes dominate both revenue and profit rankings

### 3. Reseller Pareto Analysis (`03_segment_analysis.sql`)
Same analysis applied to the 632 reseller (customer) base.

**Findings:**
- **184 of 632 resellers (29.1%)** generate 80% of revenue
- **69 of 308 profitable resellers (22.4%)** generate 80% of positive profit
- **324 resellers (51.3%)** are net unprofitable — over half the customer base
- Worst single reseller: **-$54,346 net loss**

### 4. Risk Classification (`04_risk_flags.sql`)
Every product and reseller is tagged into one of four tiers:

| Tier | Definition |
|---|---|
| ⭐ Star | Profitable + within top 80% of cumulative profit contribution |
| 🔵 Core | Profitable + in the bottom 20% of cumulative profit contribution |
| 🟠 Low-Profit | Profitable but margin < 5% of revenue |
| 🔴 Loss-Making | Negative profit — actively losing money |

---

## Key Business Insight

The 1.3% overall profit margin isn't just thin — it's structurally fragile. The company's entire profit is being generated by a minority of products and resellers, while over half its customer base and a third of its product catalog actively erode that profit.

This means a disruption to even a handful of top-performing products or resellers (supplier issue, pricing pressure, churn) could tip the business into an overall loss — a risk that's invisible if you only look at total revenue figures.

---

## Requirements

```
pandas
```

*(sqlite3 is built into Python — no separate installation needed)*

---

## Author

**Srushti Raut**
[GitHub](https://github.com/srushtiraut-bit) · [LinkedIn](https://linkedin.com/in/srushti-raut-9b15a624a)
