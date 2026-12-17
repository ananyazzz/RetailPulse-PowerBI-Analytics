# RetailPulse – End-to-End Sales & Business Analytics Dashboard

**RetailPulse** is an end-to-end Business Intelligence project analyzing retail sales, customer purchasing behavior, product performance, regional profitability, and discount-driven margin erosion on the US Superstore dataset (`9,993` deduplicated order lines, `5,009` orders, `793` customers, `2014–2017`).

## Key Findings
- **Overall Performance:** `$2,296,919.49` Total Sales | `$286,409.08` Net Profit (`12.47%` margin) | `$458.56` Average Order Value.
- **Top Performers:** *Technology* leads profitability (`Copiers` at `37.20%` margin; *Canon imageCLASS 2200 Advanced Copier* generated `$61,599.82` sales and `$25,199.93` profit).
- **Regional Gap:** **West** leads (`$108,418.45` profit, `14.94%` margin), while **Central** lags (`$39,706.36` profit, `7.92%` margin) due to a `24.04%` average discount rate.
- **The 20% Discount Cliff:** Every discount tier above `20%` is net-negative (`-10.06%` to `-119.20%` margin). Capping discounts at `20%` (holding cost and unit volume constant) lifts projected profit from `$286,409.08` to `$505,559.88` (`+$219,150.80` recovery opportunity).

## Project Structure
- `sql/` — SQLite cleaning, Star Schema DDL (`01_data_cleaning_and_star_schema.sql`), business analytics queries (`02_business_analytics_queries.sql`), and pipeline runner (`run_sql_pipeline.py`)
- `data/` — Populated SQLite database (`retailpulse.db`) and cleaned Star Schema CSV exports (`fact_sales.csv`, `dim_date.csv`, `dim_customers.csv`, `dim_products.csv`, `dim_geography.csv`, `data_quality_audit.csv`)
- `powerbi/` — Power Query (M) scripts (`power_query/`), DAX measures library (`dax/RetailPulse_Measures.dax`), custom theme JSON (`theme/RetailPulse_Theme.json`), and 5-page Power BI Desktop build guide (`POWER_BI_BUILD_GUIDE.md`)
- `dashboard/` — Self-contained interactive 5-page BI web dashboard (`index.html`, `data.js`, `build_data.py`)
- `docs/` — Executive insights & profitability strategy report (`RetailPulse_Business_Insights_Report.md`)

## Quick Start
```bash
# 1. Re-run the SQL Star Schema pipeline
python3 sql/run_sql_pipeline.py

# 2. Regenerate dashboard data payload (optional)
python3 dashboard/build_data.py

# 3. Open interactive 5-page dashboard
open dashboard/index.html
```
