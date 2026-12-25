-- Databricks notebook source
CREATE CATALOG IF NOT EXISTS global_superstore;

-- COMMAND ----------

CREATE SCHEMA IF NOT EXISTS global_superstore.raw;

CREATE SCHEMA IF NOT EXISTS global_superstore.bronze;

CREATE SCHEMA IF NOT EXISTS global_superstore.silver;

CREATE SCHEMA IF NOT EXISTS global_superstore.gold;

-- COMMAND ----------

CREATE VOLUME IF NOT EXISTS global_superstore.raw.orders;

CREATE VOLUME IF NOT EXISTS global_superstore.raw.returns;

CREATE VOLUME IF NOT EXISTS global_superstore.raw.people;

-- COMMAND ----------

SELECT *
FROM read_files(
    '/Volumes/global_superstore/raw/orders/',
    format => 'csv',
    header => true
)
LIMIT 10;

-- COMMAND ----------

SELECT COUNT(*) AS total_records
FROM read_files(
    '/Volumes/global_superstore/raw/orders/',
    format => 'csv',
    header => true
);

-- COMMAND ----------

SELECT COUNT(*) AS total_records
FROM read_files(
    '/Volumes/global_superstore/raw/people/',
    format => 'csv',
    header => true
);

-- COMMAND ----------

SELECT COUNT(*) AS total_records
FROM read_files(
    '/Volumes/global_superstore/raw/Returns/',
    format => 'csv',
    header => true
);

-- COMMAND ----------

SELECT *
FROM global_superstore.bronze.orders_bronze
LIMIT 10;

-- COMMAND ----------

SELECT COUNT(*) AS total_records
FROM global_superstore.bronze.orders_bronze;

-- COMMAND ----------

SELECT COUNT(*) AS total_records
FROM global_superstore.bronze.returns_bronze;

-- COMMAND ----------

SELECT 'Orders' AS dataset, COUNT(*) AS total_records
FROM global_superstore.bronze.orders_bronze

UNION ALL

SELECT 'Returns', COUNT(*)
FROM global_superstore.bronze.returns_bronze

UNION ALL

SELECT 'People', COUNT(*)
FROM global_superstore.bronze.people_bronze;

-- COMMAND ----------

DESCRIBE TABLE global_superstore.bronze.orders_bronze;

-- COMMAND ----------

SELECT
    COUNT(*) AS total_records,
    COUNT_IF(row_id IS NULL) AS missing_row_id,
    COUNT_IF(order_id IS NULL) AS missing_order_id,
    COUNT_IF(customer_id IS NULL) AS missing_customer_id,
    COUNT_IF(product_id IS NULL) AS missing_product_id,
    COUNT_IF(sales IS NULL) AS missing_sales,
    COUNT_IF(profit IS NULL) AS missing_profit,
    COUNT_IF(postal_code IS NULL) AS missing_postal_code
FROM global_superstore.bronze.orders_bronze;

-- COMMAND ----------

SELECT
    row_id,
    COUNT(*) AS duplicate_count
FROM global_superstore.bronze.orders_bronze
GROUP BY row_id
HAVING COUNT(*) > 1;

-- COMMAND ----------

SELECT
    order_date,
    ship_date
FROM global_superstore.bronze.orders_bronze
LIMIT 10;

-- COMMAND ----------

SELECT
    region,
    COUNT(*) AS total_records
FROM global_superstore.bronze.orders_bronze
GROUP BY region
ORDER BY total_records DESC;

-- COMMAND ----------

SELECT *
FROM global_superstore.silver.orders_silver
LIMIT 10;

-- COMMAND ----------

SELECT COUNT(*) AS total_records
FROM global_superstore.silver.orders_silver;

-- COMMAND ----------

DESCRIBE TABLE global_superstore.silver.orders_silver;

-- COMMAND ----------

SELECT 'Orders' AS dataset, COUNT(*) AS total_records
FROM global_superstore.silver.orders_silver

UNION ALL

SELECT 'Returns', COUNT(*)
FROM global_superstore.silver.returns_silver

UNION ALL

SELECT 'People', COUNT(*)
FROM global_superstore.silver.people_silver;

-- COMMAND ----------

SELECT
    order_id,
    region,
    COUNT(*) AS record_count
FROM global_superstore.silver.returns_silver
GROUP BY order_id, region
HAVING COUNT(*) > 1;

-- COMMAND ----------

SELECT
    region,
    COUNT(*) AS record_count
FROM global_superstore.silver.people_silver
GROUP BY region
HAVING COUNT(*) > 1;

-- COMMAND ----------

SELECT
    order_id,
    customer_name,
    region,
    sales,
    profit,
    returned,
    return_flag,
    regional_manager
FROM global_superstore.silver.orders_enriched
LIMIT 20;

-- COMMAND ----------

SELECT
    'Before Join' AS stage,
    SUM(sales) AS total_sales,
    SUM(profit) AS total_profit
FROM global_superstore.silver.orders_silver

UNION ALL

SELECT
    'After Join',
    SUM(sales),
    SUM(profit)
FROM global_superstore.silver.orders_enriched;

-- COMMAND ----------

SELECT
    returned,
    COUNT(*) AS total_order_lines
FROM global_superstore.silver.orders_enriched
GROUP BY returned;

-- COMMAND ----------

SELECT
    region,
    COUNT(*) AS unmatched_records
FROM global_superstore.silver.orders_enriched
WHERE regional_manager IS NULL
GROUP BY region;

-- COMMAND ----------

SELECT *
FROM global_superstore.gold.gold_sales_summary;

-- COMMAND ----------

SELECT *
FROM global_superstore.gold.gold_regional_performance
ORDER BY total_sales DESC;

-- COMMAND ----------

SELECT
    SUM(sales_contribution_pct) AS total_contribution
FROM global_superstore.gold.gold_regional_performance;

-- COMMAND ----------

SELECT
    region,
    total_sales,
    total_profit,
    profit_margin_pct
FROM global_superstore.gold.gold_regional_performance
ORDER BY total_profit DESC
LIMIT 5;

-- COMMAND ----------

SELECT *
FROM global_superstore.gold.gold_category_performance
ORDER BY total_sales DESC;

-- COMMAND ----------

SELECT
    category,
    sub_category,
    total_sales,
    total_profit,
    profit_margin_pct,
    avg_discount_pct
FROM global_superstore.gold.gold_category_performance
WHERE total_profit < 0
ORDER BY total_profit ASC;

-- COMMAND ----------

SELECT
    SUM(total_sales) AS total_sales,
    SUM(total_profit) AS total_profit
FROM global_superstore.gold.gold_category_performance;

-- COMMAND ----------

SELECT *
FROM global_superstore.gold.gold_monthly_sales
ORDER BY sales_month ASC;

-- COMMAND ----------

SELECT
    COUNT(*) AS total_months,
    MIN(sales_month) AS first_month,
    MAX(sales_month) AS last_month,

    MONTHS_BETWEEN(
        MAX(sales_month),
        MIN(sales_month)
    ) + 1 AS expected_months

FROM global_superstore.gold.gold_monthly_sales;

-- COMMAND ----------

SELECT
    sales_month,
    total_sales,
    total_profit,
    profit_margin_pct
FROM global_superstore.gold.gold_monthly_sales
ORDER BY total_sales DESC
LIMIT 5;

-- COMMAND ----------

SELECT *
FROM global_superstore.gold.gold_returns_analysis
ORDER BY return_rate_pct DESC;

-- COMMAND ----------

SELECT *
FROM global_superstore.gold.gold_shipping_performance
ORDER BY avg_shipping_days_per_line ASC;