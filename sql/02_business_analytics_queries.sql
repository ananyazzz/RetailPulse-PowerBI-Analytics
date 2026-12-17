-- ============================================================================
-- RetailPulse: Analytical SQL Queries Answering Core Business Questions
-- ============================================================================

-- Q1. Executive KPIs & Yearly Growth
WITH yearly AS (
    SELECT
        d.year,
        COUNT(DISTINCT f.order_id) AS total_orders,
        COUNT(DISTINCT f.customer_id) AS active_customers,
        SUM(f.quantity) AS total_units,
        ROUND(SUM(f.sales), 2) AS total_sales,
        ROUND(SUM(f.profit), 2) AS total_profit,
        ROUND(SUM(f.profit) * 100.0 / SUM(f.sales), 2) AS profit_margin_pct,
        ROUND(SUM(f.sales) / COUNT(DISTINCT f.order_id), 2) AS avg_order_value
    FROM fact_sales f
    JOIN dim_date d ON f.order_date_key = d.date_key
    GROUP BY d.year
)
SELECT
    year,
    total_orders,
    active_customers,
    total_units,
    total_sales,
    total_profit,
    profit_margin_pct,
    avg_order_value,
    ROUND((total_sales - LAG(total_sales) OVER (ORDER BY year)) * 100.0 /
          LAG(total_sales) OVER (ORDER BY year), 2) AS yoy_sales_growth_pct,
    ROUND((total_profit - LAG(total_profit) OVER (ORDER BY year)) * 100.0 /
          LAG(total_profit) OVER (ORDER BY year), 2) AS yoy_profit_growth_pct
FROM yearly
ORDER BY year;

-- Q2. Which products generate the highest revenue (and highest profit)?
SELECT
    p.product_id,
    p.product_name,
    p.category,
    p.sub_category,
    SUM(f.quantity) AS units_sold,
    ROUND(SUM(f.sales), 2) AS total_sales,
    ROUND(SUM(f.profit), 2) AS total_profit,
    ROUND(SUM(f.profit) * 100.0 / NULLIF(SUM(f.sales), 0), 2) AS profit_margin_pct,
    ROUND(AVG(f.discount) * 100.0, 2) AS avg_discount_pct
FROM fact_sales f
JOIN dim_products p ON f.product_key = p.product_key
GROUP BY p.product_key
ORDER BY total_sales DESC
LIMIT 15;

-- Q3. Which regions & states perform best and worst?
SELECT
    g.region,
    COUNT(DISTINCT f.order_id) AS total_orders,
    COUNT(DISTINCT g.state) AS states_covered,
    ROUND(SUM(f.sales), 2) AS total_sales,
    ROUND(SUM(f.profit), 2) AS total_profit,
    ROUND(SUM(f.profit) * 100.0 / SUM(f.sales), 2) AS profit_margin_pct,
    ROUND(AVG(f.discount) * 100.0, 2) AS avg_discount_pct,
    SUM(f.is_loss_item) AS loss_line_items
FROM fact_sales f
JOIN dim_geography g ON f.geo_key = g.geo_key
GROUP BY g.region
ORDER BY total_profit DESC;

SELECT
    g.region,
    g.state,
    COUNT(DISTINCT f.order_id) AS orders,
    ROUND(SUM(f.sales), 2) AS total_sales,
    ROUND(SUM(f.profit), 2) AS total_profit,
    ROUND(SUM(f.profit) * 100.0 / SUM(f.sales), 2) AS profit_margin_pct,
    ROUND(AVG(f.discount) * 100.0, 2) AS avg_discount_pct
FROM fact_sales f
JOIN dim_geography g ON f.geo_key = g.geo_key
GROUP BY g.region, g.state
ORDER BY total_profit ASC
LIMIT 10;

-- Q4. Monthly & Seasonal Sales Trends
SELECT
    d.year_month,
    d.year,
    d.month_short,
    COUNT(DISTINCT f.order_id) AS orders,
    ROUND(SUM(f.sales), 2) AS monthly_sales,
    ROUND(SUM(f.profit), 2) AS monthly_profit,
    ROUND(SUM(f.profit) * 100.0 / SUM(f.sales), 2) AS margin_pct
FROM fact_sales f
JOIN dim_date d ON f.order_date_key = d.date_key
GROUP BY d.year_month, d.year, d.month_short, d.month_num
ORDER BY d.year, d.month_num;

-- Q5. Which customer segments & tiers contribute the most profit?
SELECT
    c.segment,
    COUNT(DISTINCT c.customer_id) AS customers,
    COUNT(DISTINCT f.order_id) AS orders,
    ROUND(SUM(f.sales), 2) AS total_sales,
    ROUND(SUM(f.profit), 2) AS total_profit,
    ROUND(SUM(f.profit) * 100.0 / SUM(f.sales), 2) AS profit_margin_pct,
    ROUND(SUM(f.profit) / COUNT(DISTINCT c.customer_id), 2) AS profit_per_customer
FROM fact_sales f
JOIN dim_customers c ON f.customer_id = c.customer_id
GROUP BY c.segment
ORDER BY total_profit DESC;

-- Q6. Why are certain products generating losses? (Sub-category & Discount Band Matrix)
SELECT
    p.category,
    p.sub_category,
    COUNT(*) AS line_items,
    SUM(f.is_loss_item) AS loss_lines,
    ROUND(AVG(f.discount) * 100.0, 2) AS avg_discount_pct,
    ROUND(SUM(f.sales), 2) AS total_sales,
    ROUND(SUM(f.profit), 2) AS total_profit,
    ROUND(SUM(f.profit) * 100.0 / SUM(f.sales), 2) AS margin_pct
FROM fact_sales f
JOIN dim_products p ON f.product_key = p.product_key
GROUP BY p.category, p.sub_category
ORDER BY total_profit ASC;

SELECT
    f.discount_band,
    COUNT(*) AS line_items,
    ROUND(SUM(f.sales), 2) AS total_sales,
    ROUND(SUM(f.profit), 2) AS total_profit,
    ROUND(SUM(f.profit) * 100.0 / SUM(f.sales), 2) AS margin_pct,
    SUM(f.is_loss_item) AS loss_lines
FROM fact_sales f
GROUP BY f.discount_band
ORDER BY MIN(f.discount);
