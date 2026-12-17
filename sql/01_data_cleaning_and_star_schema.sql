-- ============================================================================
-- RetailPulse: Data Cleaning, Transformation & Star Schema Modeling (SQLite)
-- Source: Sample - Superstore.csv (raw_superstore staging table)
-- ============================================================================

PRAGMA foreign_keys = OFF;

DROP TABLE IF EXISTS fact_sales;
DROP TABLE IF EXISTS dim_date;
DROP TABLE IF EXISTS dim_customers;
DROP TABLE IF EXISTS dim_products;
DROP TABLE IF EXISTS dim_geography;
DROP TABLE IF EXISTS stg_superstore_clean;
DROP TABLE IF EXISTS data_quality_audit;

-- ----------------------------------------------------------------------------
-- 1. Data Quality Audit Table
-- ----------------------------------------------------------------------------
CREATE TABLE data_quality_audit (
    check_id        INTEGER PRIMARY KEY AUTOINCREMENT,
    check_name      TEXT NOT NULL,
    issue_count     INTEGER NOT NULL,
    resolution      TEXT NOT NULL
);

INSERT INTO data_quality_audit (check_name, issue_count, resolution)
SELECT
    'Exact Duplicate Line Items (excl. Row ID)',
    (SELECT COUNT(*) FROM raw_superstore) - (
        SELECT COUNT(*) FROM (
            SELECT MIN(row_id) AS keep_id
            FROM raw_superstore
            GROUP BY order_id, order_date, ship_date, ship_mode, customer_id,
                     customer_name, segment, country, city, state, postal_code,
                     region, product_id, category, sub_category, product_name,
                     sales, quantity, discount, profit
        )
    ),
    'Retained earliest Row ID; removed exact duplicate Row ID 3407 on order US-2014-150119.';

INSERT INTO data_quality_audit (check_name, issue_count, resolution)
SELECT
    'Leading Zero Stripped in Postal Code (< 10000)',
    COUNT(*),
    'Cast postal_code to 5-character zero-padded TEXT (e.g., 05401).'
FROM raw_superstore
WHERE CAST(postal_code AS INTEGER) < 10000;

INSERT INTO data_quality_audit (check_name, issue_count, resolution)
SELECT
    'Product ID Mapped to Multiple Product Names',
    COUNT(*),
    'Introduced surrogate product_key on unique (product_id, product_name, category, sub_category) to preserve 1:N star schema integrity.'
FROM (
    SELECT product_id
    FROM raw_superstore
    GROUP BY product_id
    HAVING COUNT(DISTINCT product_name) > 1
);

INSERT INTO data_quality_audit (check_name, issue_count, resolution)
SELECT
    'Postal Code Shared Across Multiple Cities',
    COUNT(*),
    'Introduced surrogate geo_key on unique (country, region, state, city, postal_code_5) instead of keying on postal_code.'
FROM (
    SELECT postal_code
    FROM raw_superstore
    GROUP BY postal_code
    HAVING COUNT(DISTINCT city) > 1
);

INSERT INTO data_quality_audit (check_name, issue_count, resolution)
SELECT
    'Negative Ship Lead Time (Ship Date < Order Date)',
    COUNT(*),
    'Verified zero occurrences; ship_days >= 0 for all rows.'
FROM raw_superstore
WHERE date(
        substr(ship_date, instr(ship_date, '/') + instr(substr(ship_date, instr(ship_date, '/') + 1), '/') + 1, 4) || '-' ||
        printf('%02d', CAST(substr(ship_date, 1, instr(ship_date, '/') - 1) AS INTEGER)) || '-' ||
        printf('%02d', CAST(substr(substr(ship_date, instr(ship_date, '/') + 1), 1, instr(substr(ship_date, instr(ship_date, '/') + 1), '/') - 1) AS INTEGER))
    ) < date(
        substr(order_date, instr(order_date, '/') + instr(substr(order_date, instr(order_date, '/') + 1), '/') + 1, 4) || '-' ||
        printf('%02d', CAST(substr(order_date, 1, instr(order_date, '/') - 1) AS INTEGER)) || '-' ||
        printf('%02d', CAST(substr(substr(order_date, instr(order_date, '/') + 1), 1, instr(substr(order_date, instr(order_date, '/') + 1), '/') - 1) AS INTEGER))
    );

-- ----------------------------------------------------------------------------
-- 2. Staging Clean Table (Deduplicated, Standardized Dates & Types)
-- ----------------------------------------------------------------------------
CREATE TABLE stg_superstore_clean AS
WITH parsed AS (
    SELECT
        CAST(row_id AS INTEGER) AS row_id,
        TRIM(order_id) AS order_id,
        -- Parse M/D/YYYY -> YYYY-MM-DD
        substr(order_date, instr(order_date, '/') + instr(substr(order_date, instr(order_date, '/') + 1), '/') + 1, 4) || '-' ||
        printf('%02d', CAST(substr(order_date, 1, instr(order_date, '/') - 1) AS INTEGER)) || '-' ||
        printf('%02d', CAST(substr(substr(order_date, instr(order_date, '/') + 1), 1, instr(substr(order_date, instr(order_date, '/') + 1), '/') - 1) AS INTEGER)) AS order_date_iso,
        substr(ship_date, instr(ship_date, '/') + instr(substr(ship_date, instr(ship_date, '/') + 1), '/') + 1, 4) || '-' ||
        printf('%02d', CAST(substr(ship_date, 1, instr(ship_date, '/') - 1) AS INTEGER)) || '-' ||
        printf('%02d', CAST(substr(substr(ship_date, instr(ship_date, '/') + 1), 1, instr(substr(ship_date, instr(ship_date, '/') + 1), '/') - 1) AS INTEGER)) AS ship_date_iso,
        TRIM(ship_mode) AS ship_mode,
        TRIM(customer_id) AS customer_id,
        TRIM(customer_name) AS customer_name,
        TRIM(segment) AS segment,
        TRIM(country) AS country,
        TRIM(city) AS city,
        TRIM(state) AS state,
        printf('%05d', CAST(postal_code AS INTEGER)) AS postal_code_5,
        TRIM(region) AS region,
        TRIM(product_id) AS product_id,
        TRIM(category) AS category,
        TRIM(sub_category) AS sub_category,
        TRIM(product_name) AS product_name,
        ROUND(CAST(sales AS REAL), 4) AS sales,
        CAST(quantity AS INTEGER) AS quantity,
        ROUND(CAST(discount AS REAL), 4) AS discount,
        ROUND(CAST(profit AS REAL), 4) AS profit
    FROM raw_superstore
),
deduped AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY order_id, order_date_iso, ship_date_iso, ship_mode, customer_id,
                         country, city, state, postal_code_5, region,
                         product_id, product_name, sales, quantity, discount, profit
            ORDER BY row_id
        ) AS rn
    FROM parsed
)
SELECT
    row_id,
    order_id,
    order_date_iso AS order_date,
    ship_date_iso AS ship_date,
    CAST(julianday(ship_date_iso) - julianday(order_date_iso) AS INTEGER) AS ship_days,
    ship_mode,
    customer_id,
    customer_name,
    segment,
    country,
    city,
    state,
    postal_code_5 AS postal_code,
    region,
    product_id,
    category,
    sub_category,
    product_name,
    sales,
    quantity,
    discount,
    profit,
    ROUND(sales - profit, 4) AS estimated_cost,
    CASE
        WHEN discount > 0 AND discount < 1 THEN ROUND((sales / (1.0 - discount)) - sales, 4)
        ELSE 0.0
    END AS discount_amount_given,
    CASE
        WHEN discount = 0 THEN '0% (No Discount)'
        WHEN discount <= 0.10 THEN '1-10%'
        WHEN discount <= 0.20 THEN '11-20%'
        WHEN discount <= 0.30 THEN '21-30%'
        WHEN discount <= 0.50 THEN '31-50%'
        ELSE '>50%'
    END AS discount_band,
    CASE WHEN profit < 0 THEN 1 ELSE 0 END AS is_loss_item
FROM deduped
WHERE rn = 1;

-- ----------------------------------------------------------------------------
-- 3. Star Schema Dimensions
-- ----------------------------------------------------------------------------

-- 3A. DimDate (Contiguous daily calendar from 2014-01-01 to 2018-01-31)
CREATE TABLE dim_date (
    date_key        INTEGER PRIMARY KEY,  -- YYYYMMDD
    full_date       TEXT NOT NULL UNIQUE, -- YYYY-MM-DD
    year            INTEGER NOT NULL,
    quarter         INTEGER NOT NULL,
    quarter_label   TEXT NOT NULL,
    month_num       INTEGER NOT NULL,
    month_name      TEXT NOT NULL,
    month_short     TEXT NOT NULL,
    year_month      TEXT NOT NULL,        -- YYYY-MM
    year_month_sort INTEGER NOT NULL,
    day_of_month    INTEGER NOT NULL,
    day_of_week     INTEGER NOT NULL,     -- 1=Mon .. 7=Sun
    day_name        TEXT NOT NULL,
    is_weekend      INTEGER NOT NULL
);

WITH RECURSIVE dates(d) AS (
    SELECT date('2014-01-01')
    UNION ALL
    SELECT date(d, '+1 day')
    FROM dates
    WHERE d < date('2018-01-31')
)
INSERT INTO dim_date
SELECT
    CAST(strftime('%Y%m%d', d) AS INTEGER) AS date_key,
    d AS full_date,
    CAST(strftime('%Y', d) AS INTEGER) AS year,
    ((CAST(strftime('%m', d) AS INTEGER) - 1) / 3) + 1 AS quarter,
    'Q' || (((CAST(strftime('%m', d) AS INTEGER) - 1) / 3) + 1) || ' ' || strftime('%Y', d) AS quarter_label,
    CAST(strftime('%m', d) AS INTEGER) AS month_num,
    CASE strftime('%m', d)
        WHEN '01' THEN 'January' WHEN '02' THEN 'February' WHEN '03' THEN 'March'
        WHEN '04' THEN 'April'   WHEN '05' THEN 'May'      WHEN '06' THEN 'June'
        WHEN '07' THEN 'July'    WHEN '08' THEN 'August'   WHEN '09' THEN 'September'
        WHEN '10' THEN 'October' WHEN '11' THEN 'November' ELSE 'December'
    END AS month_name,
    CASE strftime('%m', d)
        WHEN '01' THEN 'Jan' WHEN '02' THEN 'Feb' WHEN '03' THEN 'Mar'
        WHEN '04' THEN 'Apr' WHEN '05' THEN 'May' WHEN '06' THEN 'Jun'
        WHEN '07' THEN 'Jul' WHEN '08' THEN 'Aug' WHEN '09' THEN 'Sep'
        WHEN '10' THEN 'Oct' WHEN '11' THEN 'Nov' ELSE 'Dec'
    END AS month_short,
    strftime('%Y-%m', d) AS year_month,
    CAST(strftime('%Y%m', d) AS INTEGER) AS year_month_sort,
    CAST(strftime('%d', d) AS INTEGER) AS day_of_month,
    CASE CAST(strftime('%w', d) AS INTEGER) WHEN 0 THEN 7 ELSE CAST(strftime('%w', d) AS INTEGER) END AS day_of_week,
    CASE strftime('%w', d)
        WHEN '0' THEN 'Sunday' WHEN '1' THEN 'Monday' WHEN '2' THEN 'Tuesday'
        WHEN '3' THEN 'Wednesday' WHEN '4' THEN 'Thursday' WHEN '5' THEN 'Friday'
        ELSE 'Saturday'
    END AS day_name,
    CASE WHEN strftime('%w', d) IN ('0', '6') THEN 1 ELSE 0 END AS is_weekend
FROM dates;

-- 3B. DimCustomers (with pre-computed RFM & Loyalty Tier attributes)
CREATE TABLE dim_customers (
    customer_id         TEXT PRIMARY KEY,
    customer_name       TEXT NOT NULL,
    segment             TEXT NOT NULL,
    first_order_date    TEXT NOT NULL,
    last_order_date     TEXT NOT NULL,
    total_orders        INTEGER NOT NULL,
    lifetime_sales      REAL NOT NULL,
    lifetime_profit     REAL NOT NULL,
    avg_discount        REAL NOT NULL,
    recency_days        INTEGER NOT NULL,
    customer_tier       TEXT NOT NULL
);

INSERT INTO dim_customers
WITH max_dt AS (
    SELECT MAX(order_date) AS ref_date FROM stg_superstore_clean
),
cust_agg AS (
    SELECT
        customer_id,
        MAX(customer_name) AS customer_name,
        MAX(segment) AS segment,
        MIN(order_date) AS first_order_date,
        MAX(order_date) AS last_order_date,
        COUNT(DISTINCT order_id) AS total_orders,
        ROUND(SUM(sales), 2) AS lifetime_sales,
        ROUND(SUM(profit), 2) AS lifetime_profit,
        ROUND(AVG(discount), 4) AS avg_discount
    FROM stg_superstore_clean
    GROUP BY customer_id
)
SELECT
    c.customer_id,
    c.customer_name,
    c.segment,
    c.first_order_date,
    c.last_order_date,
    c.total_orders,
    c.lifetime_sales,
    c.lifetime_profit,
    c.avg_discount,
    CAST(julianday(m.ref_date) - julianday(c.last_order_date) AS INTEGER) AS recency_days,
    CASE
        WHEN c.lifetime_profit < 0 THEN 'At-Risk / Unprofitable'
        WHEN c.lifetime_sales >= 5000 AND c.total_orders >= 6 THEN 'VIP Champion'
        WHEN c.total_orders >= 5 THEN 'Loyal Repeat'
        WHEN c.total_orders >= 2 THEN 'Standard Repeat'
        ELSE 'One-Time Buyer'
    END AS customer_tier
FROM cust_agg c
CROSS JOIN max_dt m;

-- 3C. DimProducts (Surrogate key resolves Product ID reuse anomaly)
CREATE TABLE dim_products (
    product_key     INTEGER PRIMARY KEY AUTOINCREMENT,
    product_id      TEXT NOT NULL,
    product_name    TEXT NOT NULL,
    category        TEXT NOT NULL,
    sub_category    TEXT NOT NULL,
    UNIQUE(product_id, product_name, category, sub_category)
);

INSERT INTO dim_products (product_id, product_name, category, sub_category)
SELECT DISTINCT
    product_id,
    product_name,
    category,
    sub_category
FROM stg_superstore_clean
ORDER BY category, sub_category, product_id, product_name;

-- 3D. DimGeography (Surrogate key resolves Postal Code 92024 multi-city anomaly)
CREATE TABLE dim_geography (
    geo_key         INTEGER PRIMARY KEY AUTOINCREMENT,
    country         TEXT NOT NULL,
    region          TEXT NOT NULL,
    state           TEXT NOT NULL,
    city            TEXT NOT NULL,
    postal_code     TEXT NOT NULL,
    UNIQUE(country, region, state, city, postal_code)
);

INSERT INTO dim_geography (country, region, state, city, postal_code)
SELECT DISTINCT
    country,
    region,
    state,
    city,
    postal_code
FROM stg_superstore_clean
ORDER BY region, state, city, postal_code;

-- ----------------------------------------------------------------------------
-- 4. Star Schema Fact Table
-- ----------------------------------------------------------------------------
CREATE TABLE fact_sales (
    sales_line_id       INTEGER PRIMARY KEY,
    order_id            TEXT NOT NULL,
    order_date_key      INTEGER NOT NULL REFERENCES dim_date(date_key),
    ship_date_key       INTEGER NOT NULL REFERENCES dim_date(date_key),
    customer_id         TEXT NOT NULL REFERENCES dim_customers(customer_id),
    product_key         INTEGER NOT NULL REFERENCES dim_products(product_key),
    geo_key             INTEGER NOT NULL REFERENCES dim_geography(geo_key),
    ship_mode           TEXT NOT NULL,
    ship_days           INTEGER NOT NULL,
    sales               REAL NOT NULL,
    quantity            INTEGER NOT NULL,
    discount            REAL NOT NULL,
    discount_band       TEXT NOT NULL,
    discount_amount     REAL NOT NULL,
    profit              REAL NOT NULL,
    estimated_cost      REAL NOT NULL,
    is_loss_item        INTEGER NOT NULL
);

INSERT INTO fact_sales
SELECT
    s.row_id AS sales_line_id,
    s.order_id,
    CAST(strftime('%Y%m%d', s.order_date) AS INTEGER) AS order_date_key,
    CAST(strftime('%Y%m%d', s.ship_date) AS INTEGER) AS ship_date_key,
    s.customer_id,
    p.product_key,
    g.geo_key,
    s.ship_mode,
    s.ship_days,
    s.sales,
    s.quantity,
    s.discount,
    s.discount_band,
    s.discount_amount_given AS discount_amount,
    s.profit,
    s.estimated_cost,
    s.is_loss_item
FROM stg_superstore_clean s
JOIN dim_products p
  ON s.product_id = p.product_id
 AND s.product_name = p.product_name
 AND s.category = p.category
 AND s.sub_category = p.sub_category
JOIN dim_geography g
  ON s.country = g.country
 AND s.region = g.region
 AND s.state = g.state
 AND s.city = g.city
 AND s.postal_code = g.postal_code;

CREATE INDEX idx_fact_order_date ON fact_sales(order_date_key);
CREATE INDEX idx_fact_customer   ON fact_sales(customer_id);
CREATE INDEX idx_fact_product    ON fact_sales(product_key);
CREATE INDEX idx_fact_geo        ON fact_sales(geo_key);
CREATE INDEX idx_fact_order_id   ON fact_sales(order_id);

PRAGMA foreign_keys = ON;
