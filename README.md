# RetailPulse-PowerBI-Analytics
Retail Sales and Business Intelligence Dashboard using Power BI, SQL and Excel
<div align="center">

# RetailPulse
### End-to-End Retail Sales Analytics, Star Schema Engineering & Interactive BI

*Turning 9,994 raw Superstore transactions into a clean 5-table Star Schema, a production DAX & SQL analytics layer, and a 5-page interactive executive dashboard.*

[![Power BI](https://img.shields.io/badge/Power%20BI-DAX%20%26%20Power%20Query-F2C811?style=for-the-badge&logo=powerbi&logoColor=000000)](powerbi/POWER_BI_BUILD_GUIDE.md)
[![SQLite](https://img.shields.io/badge/SQLite-Star%20Schema%20ETL-003B57?style=for-the-badge&logo=sqlite&logoColor=white)](sql/01_data_cleaning_and_star_schema.sql)
[![Python](https://img.shields.io/badge/Python-Pipeline%20%26%20Build-3776AB?style=for-the-badge&logo=python&logoColor=white)](sql/run_sql_pipeline.py)
[![Web Dashboard](https://img.shields.io/badge/Interactive%20UI-5%20Live%20Pages-059669?style=for-the-badge)](dashboard/index.html)

<p>
  <a href="#the-story-in-30-seconds">The Story</a> &nbsp;&bull;&nbsp;
  <a href="#how-it-works">How It Works</a> &nbsp;&bull;&nbsp;
  <a href="#business-questions-answered">Key Answers</a> &nbsp;&bull;&nbsp;
  <a href="#5-page-dashboard-tour">Dashboard Tour</a> &nbsp;&bull;&nbsp;
  <a href="#deep-dive-insights">Insights</a> &nbsp;&bull;&nbsp;
  <a href="#quick-start-pick-your-path">Quick Start</a>
</p>

</div>

---

## What Is RetailPulse?

**RetailPulse** is a complete, reproducible Business Intelligence solution built on the classic US Superstore dataset (`2014–2017`). Instead of stopping at surface-level charts on a messy flat CSV, it builds the **entire analytics stack from scratch**:

1. **Audits & repairs** real-world data traps (duplicate rows, stripped ZIP leading zeros, reused Product IDs, multi-city postal codes).
2. **Models the data** into an industry-standard **5-table Star Schema** in both **SQLite SQL** and **Power Query M**.
3. **Powers two parallel BI experiences** from the exact same metrics:
   - A **zero-install Interactive Web Dashboard** ([`dashboard/index.html`](dashboard/index.html)) you can open locally in any browser.
   - A complete **Power BI Desktop Blueprint** ([`powerbi/`](powerbi/POWER_BI_BUILD_GUIDE.md)) with M scripts, a 241-line DAX measure library, custom JSON theme, and step-by-step build guide.

---

## The Story in 30 Seconds

| Total Revenue | Net Profit | Profit Margin | Total Orders | Avg Order Value | Active Customers |
| :---: | :---: | :---: | :---: | :---: | :---: |
| **\$2,296,919.49** | **\$286,409.08** | **12.47%** | **5,009** | **\$458.56** | **793** |

> [!IMPORTANT]
> **The Hidden Margin Leak ("The 20% Discount Cliff"):**
> On the surface, the business looks healthy at **\$2.30M** in sales and **12.47%** net margin. Underneath, however, **1,870 order lines (`18.71%`) actually lose money**—wiping out **\$156,119.23** in gross profit.
>
> **Why?** Every single discount tier **above 20%** is net-negative. Capping line-item discounts at **20%** (holding unit cost and order volume constant) lifts projected net profit from **\$286,409.08** to **\$505,559.88**—a **+\$219,150.80 (+76.5%) profit recovery**.

---

## How It Works

### End-to-End Architecture

Raw transaction data passes through a deterministic cleaning and modeling pipeline before feeding both the standalone web BI app and Power BI Desktop:

```mermaid
flowchart LR
    A["Raw CSV\nSample - Superstore.csv\n(9,994 rows)"] --> B["Audit & Cleaning\nSQLite SQL / Power Query M\n(Dedupe, Types, Surrogate Keys)"]
    B --> C["5-Table Star Schema\ndata/retailpulse.db\ndata/cleaned/*.csv"]
    C --> D["Payload Builder\ndashboard/build_data.py\n-> dashboard/data.js"]
    D --> E["Interactive Web BI\ndashboard/index.html\n(5 Pages + What-If Slider)"]
    C --> F["Power BI Desktop\nDAX + Custom JSON Theme\n(5-Page Executive Report)"]
```

### Why a Star Schema Instead of One Flat Table?

Real-world datasets break naive flat-table reporting. During the automated audit ([`sql/01_data_cleaning_and_star_schema.sql`](sql/01_data_cleaning_and_star_schema.sql)), RetailPulse caught and fixed **5 structural data issues** before any KPI was calculated:

- **Duplicate transactions inflate revenue:** Found and removed exact duplicate `Row ID 3407` on order `US-2014-150119`, leaving **`9,993` clean order lines**.
- **Excel/CSV strips Northeast ZIP codes:** `449` rows lost their leading zero (e.g., `5401` instead of `05401`), fixed by formatting `postal_code` as 5-character `TEXT`.
- **Natural keys aren't unique:** `32` `product_id` codes map to multiple product names, and `1` postal code (`92024`) spans multiple cities. Introducing surrogate keys (`product_key` for `1,894` SKUs and `geo_key` for `632` locations) guarantees clean `1:Many` relationships without double-counting.

<details>
<summary><strong>📐 View Star Schema ER Diagram & Full Data Quality Audit Log</strong></summary>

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

| Check | Issues Found | Engineering Resolution |
| :--- | :---: | :--- |
| **Exact Duplicate Line Items** | `1` | Retained earliest `Row ID`; removed duplicate `Row ID 3407` on order `US-2014-150119` (`9,993` rows kept) |
| **Stripped Leading Zeros in Postal Code** | `449` | Cast `postal_code` to 5-character zero-padded `TEXT` (e.g., `05401`) |
| **Product ID Mapped to Multiple Names** | `32` | Added surrogate `product_key` on `(product_id, product_name, category, sub_category)` (`1,894` SKUs) |
| **Postal Code Shared Across Multiple Cities** | `1` | Added surrogate `geo_key` on `(country, region, state, city, postal_code)` (`632` locations; resolves `92024`) |
| **Negative Ship Lead Time (`Ship < Order`)** | `0` | Verified `ship_days >= 0` across all `9,993` records |

</details>

---

## Business Questions Answered

RetailPulse was designed around six core questions retail leaders ask every week:

| # | Business Question | Data-Backed Answer |
| :---: | :--- | :--- |
| **1** | **Which products drive revenue—and which quietly lose money?** | **Phones** lead revenue (**\$330.01K**) and **Copiers** lead profit (**\$55.62K**, `37.20%` margin). Meanwhile, **Tables** (#4 in revenue at **\$206.97K**) lose **-\$17.73K** (`-8.56%` margin). |
| **2** | **Which regions and states perform best and worst?** | **West** is #1 (**+\$108.42K** profit, `14.94%` margin); **Central** is worst (`7.92%` margin) due to **24.04%** avg discounting. **CA + NY** create **52.5%** of all company profit, while **TX, OH, PA, IL** generate the steepest losses. |
| **3** | **What are the yearly and seasonal sales trends?** | Revenue dipped slightly in 2015 (`-2.78%`), then surged **+29.47%** (2016) and **+20.36%** (2017). Every year peaks sharply in **H2/Q4** (peaking **Nov 2017 at \$118.45K**), while **Jan–Feb** are consistently slowest. |
| **4** | **Which customer segments and tiers matter most?** | **Consumer** brings the most total profit (**\$134.12K**), while **Home Office** has the highest margin (**14.05%**) and profit/customer (**\$407.50**). **89 VIP Champions** (`11.2%` of buyers) drive **47.8%** of total net profit. |
| **5** | **Why are certain products unprofitable?** | Aggressive discounting: **0%** discount orders earn **29.51%** margin (`0` losses), whereas **>20%** discounts lose money across every tier (`-10.06%` to `-119.20%` margin). |
| **6** | **What actions recover the most profit?** | Enforce a **20% discount approval guardrail** (**+\$219.15K** recovery), replace blanket Central-region promos with tiered rebates, and bundle or reprice **Tables** & high-ticket machines. |

📄 *Read the full strategy breakdown in [docs/RetailPulse_Business_Insights_Report.md](docs/RetailPulse_Business_Insights_Report.md).*

---

## 5-Page Dashboard Tour

Both the **Interactive Web Dashboard** ([`dashboard/index.html`](dashboard/index.html)) and the **Power BI Desktop Blueprint** ([`powerbi/POWER_BI_BUILD_GUIDE.md`](powerbi/POWER_BI_BUILD_GUIDE.md)) share the same 5-page analytical layout with synchronized global filters (`Year`, `Region`, `Segment`, `Category`):

| Page | Focus Area | What You Can Explore |
| :---: | :--- | :--- |
| **Page 1** | **Executive Sales** | Top-line KPI cards, monthly revenue vs. margin seasonality combo chart, category revenue donut, interactive region filter bars, and top 10 revenue products. |
| **Page 2** | **Sales Performance** | `2014–2017` YoY growth trajectory, 3-month moving average trendline, `Category → Sub-Category` performance matrix, and margin-colored top 15 products. |
| **Page 3** | **Customer Analytics** | Segment profitability (`Consumer`, `Corporate`, `Home Office`), RFM loyalty tiers (`VIP Champion` to `At-Risk / Unprofitable`), `98.49%` repeat buyer metrics, and shipping mode SLA analysis. |
| **Page 4** | **Regional Performance** | Clickable **49-state profit heatmap tiles**, regional scorecard, Top 10 vs. Bottom 10 states comparison, and sortable state explorer. |
| **Page 5** | **Profitability & Discount** | **The Discount Cliff** chart (`0%` to `>50%`), sub-category discount vs. margin scatter plot, bottom 15 loss-making SKUs, and a live **`0%–50%` What-If Discount Cap Simulator**. |

---

## Deep-Dive Insights

### 1. The 20% Discount Cliff

Notice the sharp profitability boundary right at **20%**: once discounts cross `21%`, nearly every transaction turns red.

| Status | Discount Band | Line Items | Sales | Net Profit | Margin % | Loss Lines |
| :---: | :--- | :---: | :---: | :---: | :---: | :---: |
| 🟢 | **0% (No Discount)** | `4,798` | \$1,087,908.47 | **+\$320,987.60** | **+29.51%** | `0` (`0%`) |
| 🟢 | **1–10%** | `94` | \$54,369.35 | +\$9,029.18 | +16.61% | `4` (`4.3%`) |
| 🟢 | **11–20%** | `3,709` | \$792,152.89 | +\$91,756.30 | +11.58% | `519` (`14.0%`) |
| 🔴 | **21–30%** | `226` | \$102,945.28 | **-\$10,357.22** | **-10.06%** | `207` (`91.6%`) |
| 🔴 | **31–50%** | `310` | \$195,314.76 | **-\$48,447.73** | **-24.80%** | `284` (`91.6%`) |
| 🔴 | **>50%** | `856` | \$64,228.74 | **-\$76,559.05** | **-119.20%** | `856` (`100%`) |

### 2. Regional Profit & Discount Contrast

| Region | Orders | Sales | Net Profit | Margin % | Avg Discount % | Key Takeaway |
| :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| **West** | `1,611` | \$725,457.82 | **+\$108,418.45** | **14.94%** | `10.93%` | Best profit & margin; anchored by **California** (**+\$76.38K**) |
| **East** | `1,401` | \$678,499.87 | +\$91,534.84 | 13.49% | `14.53%` | Driven by **New York** (**+\$74.04K**), dragged by **OH** & **PA** |
| **South** | `822` | \$391,721.91 | +\$46,749.43 | 11.93% | `14.73%` | Lowest sales volume; solid baseline profitability |
| **Central** | `1,175` | \$501,239.89 | **+\$39,706.36** | **7.92%** | **24.04%** | Highest avg discounting; **TX** (**-\$25.73K**) & **IL** (**-\$12.61K**) bleed margin |

### 3. Product & Customer Polarization

- **Product Stars vs. Margin Drains:** *Canon imageCLASS 2200 Advanced Copier* is #1 in both revenue (**\$61.60K**) and profit (**\$25.20K**, `40.91%` margin). Meanwhile, high-ticket items like *Cisco TelePresence EX90* (`50%` discount) and *Cubify CubeX 3D Printers* (`40–53%` discounts) generate steep unit losses.
- **High Retention, Skewed Value:** `781` of `793` customers (**98.49%**) are repeat buyers averaging `6.32` orders. **89 VIP Champions** (`11.2%` of customers) generate **\$136,771.32** (**47.8%** of total profit), while **155 At-Risk / Unprofitable** buyers account for **-\$71,212.43** in net losses.

<details>
<summary><strong>📐 View DAX Measure Folders & Power BI Model Configuration</strong></summary>

The DAX library in [`powerbi/dax/RetailPulse_Measures.dax`](powerbi/dax/RetailPulse_Measures.dax) organizes measures across 5 folders:
1. **Core Financial & Volume KPIs:** `Total Sales`, `Total Profit`, `Total Cost`, `Profit Margin %`, `Total Orders`, `Average Order Value (AOV)`, `Weighted Avg Discount %`, `Avg Shipping Lead Time (Days)`
2. **Time Intelligence & Growth:** `Sales PY`, `Sales YoY Growth %`, `Profit PY`, `Profit YoY Growth %`, `Sales MoM %`, `Sales YTD`, `Profit YTD`, `Sales 3M Moving Avg`
3. **Customer Analytics & Segmentation:** `Active Customers`, `Revenue per Customer`, `Profit per Customer`, `Orders per Customer`, `Repeat Customer Rate %`, `Segment Sales Share %`
4. **Regional & Shipping Performance:** `Region Sales Share %`, `Region Profit Rank`, `State Profit Rank`
5. **Profitability & What-If Simulation:** `Loss-Making Line Items`, `Loss Line Item %`, `Total Gross Loss $`, `Unprofitable Products Count`, `Profit Status Color`, `Simulated Profit (20% Discount Cap)`, `Profit Recovery Opportunity $`

All Star Schema relationships use **Single Cross-Filter Direction (`Dimension → Fact`)**, **`1:Many (1:*)`**, with `dim_date[date_key] → fact_sales[order_date_key]` active and `dim_date[date_key] → fact_sales[ship_date_key]` inactive.

</details>

---

## Quick Start (Pick Your Path)

### Path A: Explore the Interactive Dashboard Immediately (Zero Setup)
No Python, SQL, or Power BI installation needed—all normalized data is already bundled into `dashboard/data.js`:

```bash
open dashboard/index.html
```
*(Or double-click `dashboard/index.html` in Finder / Explorer.)*

### Path B: Rebuild the SQLite Star Schema & Payload from Scratch
Requires **Python 3** (uses only the Python standard library—no `pip install` needed):

```bash
# 1. Clean raw CSV, build SQLite Star Schema, and export data/cleaned/*.csv
python3 sql/run_sql_pipeline.py

# 2. (Optional) Run the business analytics SQL queries directly in SQLite
sqlite3 -header -column data/retailpulse.db < sql/02_business_analytics_queries.sql

# 3. (Optional) Regenerate dashboard/data.js from data/retailpulse.db
python3 dashboard/build_data.py
```

### Path C: Build the Report in Power BI Desktop
1. **Load Data:** Import the 5 Star Schema CSVs from [`data/cleaned/`](data/cleaned/) *(or paste the 6 M scripts from [`powerbi/power_query/`](powerbi/power_query/) in Power Query Advanced Editor)*.
2. **Apply Theme:** Go to **View &rarr; Themes &rarr; Browse for themes** and load [`powerbi/theme/RetailPulse_Theme.json`](powerbi/theme/RetailPulse_Theme.json).
3. **Add Measures & Visuals:** Paste the measures from [`powerbi/dax/RetailPulse_Measures.dax`](powerbi/dax/RetailPulse_Measures.dax) and follow [`powerbi/POWER_BI_BUILD_GUIDE.md`](powerbi/POWER_BI_BUILD_GUIDE.md).

---

## Project Map

```text
├── Sample - Superstore.csv                     # Raw source transactions (9,994 rows)
├── sql/
│   ├── 01_data_cleaning_and_star_schema.sql    # SQLite cleaning, audit log & Star Schema DDL
│   ├── 02_business_analytics_queries.sql       # Reusable SQL queries for all 6 business questions
│   └── run_sql_pipeline.py                     # Rebuilds SQLite DB & exports cleaned CSVs
├── data/
│   ├── retailpulse.db                          # Populated SQLite Star Schema database
│   └── cleaned/                                # 5 Star Schema CSVs + data_quality_audit.csv
├── powerbi/
│   ├── power_query/                            # 6 modular Power Query (.m) transformation scripts
│   ├── dax/RetailPulse_Measures.dax            # Complete DAX measures & 20% Discount Cap simulation
│   ├── theme/RetailPulse_Theme.json            # Custom executive Power BI color & typography theme
│   └── POWER_BI_BUILD_GUIDE.md                 # Step-by-step 5-page Power BI Desktop guide
├── dashboard/
│   ├── index.html                              # Self-contained 5-page interactive web BI dashboard
│   ├── data.js                                 # Normalized Star Schema payload (9,993 lines)
│   └── build_data.py                           # Regenerates data.js directly from retailpulse.db
└── docs/
    └── RetailPulse_Business_Insights_Report.md # Executive insights & profitability strategy memo
```
