<div align="center">

# RetailPulse &mdash; End-to-End Sales & Business Intelligence

**Transforming raw retail transaction data into an executive Star Schema, DAX analytics engine, and 5-page interactive BI dashboard.**

![Power BI](https://img.shields.io/badge/Power%20BI-DAX%20%26%20Power%20Query-F2C811?style=for-the-badge&logo=powerbi&logoColor=000000)
![SQLite](https://img.shields.io/badge/SQL-Star%20Schema%20ETL-003B57?style=for-the-badge&logo=sqlite&logoColor=white)
![Python](https://img.shields.io/badge/Python-Data%20Pipeline-3776AB?style=for-the-badge&logo=python&logoColor=white)
![Dashboard](https://img.shields.io/badge/Interactive%20UI-5%20Dashboard%20Pages-059669?style=for-the-badge)

</div>

---

## Executive Snapshot

| Total Revenue | Net Profit | Profit Margin | Total Orders | Average Order Value | Active Customers |
| :---: | :---: | :---: | :---: | :---: | :---: |
| **\$2,296,919.49** | **\$286,409.08** | **12.47%** | **5,009** | **\$458.56** | **793** |

> **Headline Strategic Finding:** Across `9,993` cleaned order lines (`2014–2017`), every discount tier above **20%** is net-negative—eroding **\$156,119.23** in gross losses across `1,870` line items. Simulating a **20% discount guardrail** (holding cost and unit volume constant) lifts projected net profit to **\$505,559.88** (**+\$219,150.80 / +76.5% recovery**).

---

## Business Objectives

RetailPulse was designed to help retail managers and executives answer six core operational questions:

1. **Which products generate the highest revenue** (and which high-revenue items secretly lose money)?
2. **Which regions and states perform best and worst**—and why?
3. **What are the monthly and yearly sales trends** across seasons?
4. **Which customer segments and loyalty tiers contribute the most profit?**
5. **Why are certain products generating losses?**
6. **What actionable pricing and portfolio strategies can improve profitability?**

---

## Architecture & Data Engineering

Raw data from `Sample - Superstore.csv` (`9,994` rows) is audited, cleaned, and modeled into a **5-table Star Schema** using both **SQLite SQL** (`sql/`) and **Power Query M** (`powerbi/power_query/`).

```mermaid
erDiagram
    fact_sales }o--|| dim_date : "order_date_key / ship_date_key"
    fact_sales }o--|| dim_customers : "customer_id"
    fact_sales }o--|| dim_products : "product_key"
    fact_sales }o--|| dim_geography : "geo_key"

    fact_sales {
        int sales_line_id PK
        text order_id
        int order_date_key FK
        int ship_date_key FK
        text customer_id FK
        int product_key FK
        int geo_key FK
        text ship_mode
        int ship_days
        real sales
        int quantity
        real discount
        text discount_band
        real discount_amount
        real profit
        real estimated_cost
        int is_loss_item
    }
    dim_date {
        int date_key PK
        text full_date
        int year
        int quarter
        int month_num
        text year_month
    }
    dim_customers {
        text customer_id PK
        text customer_name
        text segment
        int total_orders
        real lifetime_sales
        real lifetime_profit
        int recency_days
        text customer_tier
    }
    dim_products {
        int product_key PK
        text product_id
        text product_name
        text category
        text sub_category
    }
    dim_geography {
        int geo_key PK
        text country
        text region
        text state
        text city
        text postal_code
    }
```

### Data Quality Audit & Fixes Applied
| Audit Check | Issues Found | Engineering Resolution |
| :--- | :---: | :--- |
| **Exact Duplicate Line Items** | `1` | Removed duplicate `Row ID 3407` on order `US-2014-150119`, retaining `9,993` clean rows |
| **Stripped Leading Zeros in ZIP Codes** | `449` | Cast `postal_code` to 5-character zero-padded `TEXT` (e.g., `05401`) |
| **Product ID Reuse Collisions** | `32` | Introduced surrogate `product_key` on unique `(product_id, product_name, category, sub_category)` (`1,894` SKUs) |
| **Multi-City Postal Code Collision** | `1` | Introduced surrogate `geo_key` on unique `(country, region, state, city, postal_code)` (`632` locations; resolves `92024`) |
| **Negative Shipping Lead Time** | `0` | Validated `ship_days >= 0` across all `9,993` records |

---

## 5-Page Dashboard Overview

Both the **Power BI Desktop Blueprint** (`powerbi/`) and the **Interactive Web Dashboard** (`dashboard/index.html`) implement the same 5 analytical pages with synchronized `Year`, `Region`, `Segment`, and `Category` filters:

| Page | Title | Key Analytical Capabilities |
| :---: | :--- | :--- |
| **Page 1** | **Executive Sales Dashboard** | Top-line KPI cards, monthly revenue & margin seasonality combo chart, category donut, regional profit comparison, and top 10 revenue products |
| **Page 2** | **Sales Performance Analysis** | 2014&ndash;2017 YoY growth trajectory (`+29.47%` in 2016, `+20.36%` in 2017), 3-month moving average trendline, 17 sub-category matrix, and color-coded top 15 products |
| **Page 3** | **Customer Analytics Dashboard** | Segment profitability (`Consumer`, `Corporate`, `Home Office`), RFM loyalty tiers (`VIP Champion` to `At-Risk / Unprofitable`), repeat buyer rate (`98.49%`), and ship mode SLA analysis |
| **Page 4** | **Regional Performance Dashboard** | Interactive 49-state profit heatmap tiles, regional scorecard, top 10 vs. bottom 10 states, and sortable state explorer |
| **Page 5** | **Profitability & Discount Analysis** | The **Discount Cliff** chart (`0%` to `>50%`), sub-category discount vs. margin scatter plot, bottom 15 loss-making SKUs, and real-time **What-If Discount Cap Simulator** |

---

## Key Business Insights

### 1. Product Performance: Revenue vs. Profitability
- **Phones** lead sub-category revenue (**\$330,007.05**, `13.49%` margin), while **Copiers** lead net profit (**\$55,617.82**, `37.20%` margin).
- **Canon imageCLASS 2200 Advanced Copier** is #1 in both revenue (**\$61,599.82**) and profit (**\$25,199.93**, `40.91%` margin).
- Conversely, **Tables** (#4 revenue at **\$206,965.53**) lose **-\$17,725.48** (`-8.56%` margin) and high-ticket machines like *Cubify CubeX 3D Printers* and *Cisco EX90* lose money under `40–53%` markdowns.

### 2. Regional & State Performance
| Region | Orders | Sales | Net Profit | Margin % | Avg Discount % |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **West** | 1,611 | \$725,457.82 | **\$108,418.45** | **14.94%** | 10.93% |
| **East** | 1,401 | \$678,499.87 | \$91,534.84 | 13.49% | 14.53% |
| **South** | 822 | \$391,721.91 | \$46,749.43 | 11.93% | 14.73% |
| **Central** | 1,175 | \$501,239.89 | **\$39,706.36** | **7.92%** | **24.04%** |

- **California** (**+\$76,381.39**) and **New York** (**+\$74,038.55**) generate **52.5%** of company net profit.
- **Texas** (**-\$25,729.36**, `37.02%` avg discount), **Ohio** (**-\$16,959.32**, `32.50%`), **Pennsylvania** (**-\$15,559.96**, `32.86%`), and **Illinois** (**-\$12,607.89**, `39.00%`) account for the steepest state losses.

### 3. The 20% Discount Cliff
| Discount Band | Line Items | Sales | Net Profit | Margin % | Loss Lines |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **0% (No Discount)** | 4,798 | \$1,087,908.47 | **+\$320,987.60** | **29.51%** | 0 |
| **1&ndash;10%** | 94 | \$54,369.35 | +\$9,029.18 | 16.61% | 4 |
| **11&ndash;20%** | 3,709 | \$792,152.89 | +\$91,756.30 | 11.58% | 519 |
| **21&ndash;30%** | 226 | \$102,945.28 | **-\$10,357.22** | **-10.06%** | 207 |
| **31&ndash;50%** | 310 | \$195,314.76 | **-\$48,447.73** | **-24.80%** | 284 |
| **>50%** | 856 | \$64,228.74 | **-\$76,559.05** | **-119.20%** | 856 |

### 4. Customer Segmentation
- **Consumer** leads total profit (**\$134,119.21**, `11.55%` margin), **Corporate** contributes **\$91,979.13** (`13.03%`), and **Home Office** achieves the highest margin (**14.05%**) and profit per customer (**\$407.50**).
- **89 VIP Champions** (`11.2%` of customers) produce **\$136,771.32** in profit (`47.8%` of total net profit), while **155 At-Risk / Unprofitable** buyers generate **-\$71,212.43** in net losses.

---

## Repository Structure

```text
├── Sample - Superstore.csv                     # Raw source dataset (9,994 rows)
├── sql/
│   ├── 01_data_cleaning_and_star_schema.sql    # SQLite cleaning, audit & Star Schema DDL
│   ├── 02_business_analytics_queries.sql       # Analytical SQL queries for business KPIs
│   └── run_sql_pipeline.py                     # End-to-end SQLite build & CSV export script
├── data/
│   ├── retailpulse.db                          # Populated SQLite Star Schema database
│   └── cleaned/                                # Exported Star Schema CSVs + audit log
├── powerbi/
│   ├── power_query/                            # 6 modular Power Query (.m) scripts
│   ├── dax/RetailPulse_Measures.dax            # Complete DAX measures & What-If library
│   ├── theme/RetailPulse_Theme.json            # Custom Power BI Executive Theme JSON
│   └── POWER_BI_BUILD_GUIDE.md                 # Step-by-step 5-page Power BI Desktop guide
├── dashboard/
│   ├── index.html                              # Self-contained 5-page interactive dashboard
│   ├── data.js                                 # Normalized Star Schema payload (9,993 lines)
│   └── build_data.py                           # Rebuilds data.js from data/retailpulse.db
└── docs/
    └── RetailPulse_Business_Insights_Report.md # Full executive insights & strategy report
```

---

## Quick Start

```bash
# 1. Run the SQL cleaning & Star Schema pipeline
python3 sql/run_sql_pipeline.py

# 2. (Optional) Execute analytical queries directly in SQLite
sqlite3 -header -column data/retailpulse.db < sql/02_business_analytics_queries.sql

# 3. (Optional) Regenerate dashboard payload from SQLite
python3 dashboard/build_data.py

# 4. Launch the interactive 5-page BI dashboard locally
open dashboard/index.html
```

To build the `.pbix` in **Power BI Desktop**:
1. Import the CSVs from `data/cleaned/` (or paste the M scripts from `powerbi/power_query/`).
2. Apply `powerbi/theme/RetailPulse_Theme.json` via **View &rarr; Themes &rarr; Browse for themes**.
3. Load the DAX measures from `powerbi/dax/RetailPulse_Measures.dax` and follow `powerbi/POWER_BI_BUILD_GUIDE.md`.
