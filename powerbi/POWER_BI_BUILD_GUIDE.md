# RetailPulse – Power BI Desktop Implementation & 5-Page Visual Guide

This guide walks through assembling the **RetailPulse** Power BI report from either the pre-cleaned Star Schema CSVs (`data/cleaned/`) or the Power Query M scripts (`powerbi/power_query/`), applying the custom theme (`powerbi/theme/RetailPulse_Theme.json`), loading the DAX measures (`powerbi/dax/RetailPulse_Measures.dax`), and configuring all five interactive dashboard pages.

---

## 1. Data Loading & Star Schema Relationships

### Option A: Load Pre-Cleaned Star Schema CSVs (Fastest)
Import the five tables from `data/cleaned/`:
1. `fact_sales.csv`
2. `dim_date.csv`
3. `dim_customers.csv`
4. `dim_products.csv`
5. `dim_geography.csv`

### Option B: Load Raw CSV via Power Query M Scripts
In Power BI Desktop (**Home → Transform Data → Advanced Editor**), create the six queries in `powerbi/power_query/` in order:
1. `Staging_Superstore` (`01_Staging_Superstore.m`) — uncheck *Enable Load* so it acts purely as staging.
2. `DimDate` (`02_DimDate.m`)
3. `DimCustomer` (`03_DimCustomer.m`)
4. `DimProduct` (`04_DimProduct.m`)
5. `DimGeography` (`05_DimGeography.m`)
6. `FactSales` (`06_FactSales.m`)

### Star Schema Relationships (Model View)
Set all relationships as **Single Cross-Filter Direction (Dimension → Fact)**, **1:Many (1:*)**:

| From Table (1) | From Column | To Table (*) | To Column | Status |
|---|---|---|---|---|
| `dim_date` | `date_key` | `fact_sales` | `order_date_key` | **Active** |
| `dim_date` | `date_key` | `fact_sales` | `ship_date_key` | Inactive (for `USERELATIONSHIP` if needed) |
| `dim_customers` | `customer_id` | `fact_sales` | `customer_id` | **Active** |
| `dim_products` | `product_key` | `fact_sales` | `product_key` | **Active** |
| `dim_geography` | `geo_key` | `fact_sales` | `geo_key` | **Active** |

**Mark as Date Table:** Right-click `dim_date` → **Mark as date table** → select `full_date`.
**Sort By Column:**
- `dim_date[month_name]` → Sort by `dim_date[month_num]`
- `dim_date[month_short]` → Sort by `dim_date[month_num]`
- `dim_date[year_month]` → Sort by `dim_date[year_month_sort]`

**Data Categories (for Maps):**
- `dim_geography[country]` → Country/Region
- `dim_geography[state]` → State or Province
- `dim_geography[city]` → City
- `dim_geography[postal_code]` → Postal Code

---

## 2. Theme & DAX Setup

1. **Import Theme:** **View → Themes → Browse for themes** → select `powerbi/theme/RetailPulse_Theme.json`.
2. **Create Measures Table:** **Home → Enter Data** → name table `_Measures`, then paste each measure from `powerbi/dax/RetailPulse_Measures.dax` and organize into Display Folders (`01 Core KPIs`, `02 Time Intelligence`, `03 Customer Analytics`, `04 Regional`, `05 Profitability & Simulation`).
3. **Sync Slicers:** Place a top header slicer bar (`Year`, `Region`, `Segment`, `Category`) on Page 1 and sync across Pages 1–5 (**View → Sync slicers**).

---

## 3. Five-Page Dashboard Blueprint

### Page 1: Executive Sales Dashboard
- **Purpose:** C-suite single-glance pulse on revenue, profit, margin, order volume, and strategic hotspots.
- **Top KPI Row (5 Cards):**
  1. `[Total Sales]` (`$2.30M`) with `[Sales YoY Growth %]` callout
  2. `[Total Profit]` (`$286.41K`) with `[Profit YoY Growth %]` callout
  3. `[Profit Margin %]` (`12.47%`)
  4. `[Total Orders]` (`5,009`)
  5. `[Average Order Value (AOV)]` (`$458.56`)
- **Middle Row:**
  - *Line & Clustered Column Chart* (60% width): X-Axis = `dim_date[year_month]`, Column Y = `[Total Sales]`, Line Y = `[Profit Margin %]` (shows Q4 seasonality & margin compression).
  - *Donut Chart* (40% width): Legend = `dim_products[category]`, Values = `[Total Sales]`, Tooltip = `[Total Profit]`, `[Profit Margin %]`.
- **Bottom Row:**
  - *Clustered Bar Chart* (50%): Y = `dim_geography[region]`, X = `[Total Sales]` & `[Total Profit]`.
  - *Table / Top N Visual* (50%): Top 10 `dim_products[product_name]` by `[Total Sales]` with conditional data bars on `[Total Profit]`.

### Page 2: Sales Performance Analysis
- **Purpose:** Deep dive into monthly/yearly sales trends, YoY velocity, category mix, and product winners.
- **Top KPI Row:** `[Sales YTD]`, `[Sales PY]`, `[Sales YoY Growth %]`, `[Total Quantity]`, `[Avg Unit Selling Price]`.
- **Visuals:**
  - *Area / Line Chart*: `[Total Sales]` vs `[Sales 3M Moving Avg]` across `dim_date[year_month]`.
  - *Clustered Column Chart*: Yearly Sales & Profit (`2014`–`2017`) with YoY % data labels.
  - *Matrix Visual*: Rows = `Category → Sub-Category`, Columns = `Year`, Values = `[Total Sales]`, `[Total Profit]`, `[Profit Margin %]`.
  - *Horizontal Bar Chart*: Top 15 Products by `[Total Sales]` (color-coded by `[Profit Status Color]`).

### Page 3: Customer Analytics Dashboard
- **Purpose:** Understand customer segments, loyalty tiers, repeat purchase behavior, and shipping preferences.
- **Top KPI Row:** `[Active Customers]` (`793`), `[Repeat Customer Rate %]` (`98.49%`), `[Revenue per Customer]` (`$2,896.49`), `[Profit per Customer]` (`$361.17`), `[Orders per Customer]` (`6.32`).
- **Visuals:**
  - *Clustered Bar Chart*: `dim_customers[segment]` (`Consumer`, `Corporate`, `Home Office`) comparing `[Total Sales]` vs `[Total Profit]`.
  - *Stacked Bar / Treemap*: `dim_customers[customer_tier]` (`VIP Champion`, `Loyal Repeat`, `Standard Repeat`, `One-Time Buyer`, `At-Risk / Unprofitable`) by Customer Count and `[Total Profit]`.
  - *Scatter Chart*: X = `dim_customers[total_orders]`, Y = `[Total Profit]`, Size = `[Total Sales]`, Legend = `Segment` (identifies high-volume unprofitable buyers).
  - *Clustered Column Chart*: `fact_sales[ship_mode]` by `[Total Orders]`, `[Avg Shipping Lead Time (Days)]`, and `[Profit Margin %]`.

### Page 4: Regional Performance Dashboard
- **Purpose:** Compare best- and worst-performing regions, states, and cities to pinpoint geographic margin leakage.
- **Top KPI Row:** `[Region Sales Share %]`, Top Region (`West: $108.42K`), Lowest Margin Region (`Central: 7.92%`), `[Avg Shipping Lead Time (Days)]`.
- **Visuals:**
  - *Filled Map (Choropleth)*: Location = `dim_geography[state]`, Color Saturation = `[Total Profit]` (diverging Red `#DC2626` → Amber `#F59E0B` → Emerald `#059669`).
  - *Clustered Bar Chart*: All 4 Regions comparing `[Total Sales]`, `[Total Profit]`, and `[Average Discount %]`.
  - *Top 10 vs Bottom 10 States Side-by-Side Bar Charts*: Highlights California (`+$76.38K`) & New York (`+$74.04K`) vs Texas (`-$25.73K`), Ohio (`-$16.96K`), Pennsylvania (`-$15.56K`), Illinois (`-$12.61K`).
  - *Drill-Through Table*: `Region → State → City` with `[Total Orders]`, `[Total Sales]`, `[Total Profit]`, `[Profit Margin %]`, `[Average Discount %]`.

### Page 5: Profitability & Discount Analysis
- **Purpose:** Root-cause diagnosis of loss-making products and quantification of discount-cap recovery strategy.
- **Top KPI Row:** `[Loss-Making Line Items]` (`1,870`), `[Loss Line Item %]` (`18.71%`), `[Total Gross Loss $]` (`-$156.12K`), `[Simulated Profit (20% Discount Cap)]` (`$505.56K`), `[Profit Recovery Opportunity $]` (`+$219.15K`).
- **Visuals:**
  - *Combo Chart (Discount Cliff)*: X = `fact_sales[discount_band]` (`0%`, `1-10%`, `11-20%`, `21-30%`, `31-50%`, `>50%`), Column = `[Total Profit]` (colored Green above 0, Red below 0), Line = `[Profit Margin %]`.
  - *Scatter Plot*: X = `[Average Discount %]`, Y = `[Profit Margin %]`, Details = `dim_products[sub_category]`, Size = `[Total Sales]` (proves negative correlation between discounting and margin).
  - *Diverging Bar Chart*: All 17 `Sub-Category` items sorted by `[Total Profit]` from Copiers (`+$55.62K`) down to Tables (`-$17.73K`).
  - *Actionable Table*: Bottom 15 Loss-Making Products with `[Total Sales]`, `[Total Profit]`, `[Average Discount %]`, and `[Loss-Making Line Items]`.
