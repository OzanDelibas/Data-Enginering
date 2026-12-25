CREATE OR REFRESH MATERIALIZED VIEW gold_monthly_sales

COMMENT 'Monthly sales, profitability and revenue growth analysis.'

AS

WITH monthly_sales AS (

    SELECT
        CAST(DATE_TRUNC('MONTH', order_date) AS DATE) AS sales_month,

        SUM(sales) AS total_sales,
        SUM(profit) AS total_profit,

        COUNT(DISTINCT order_id, region) AS total_orders,

        COUNT(DISTINCT customer_id) AS total_customers,

        SUM(quantity) AS total_quantity

    FROM global_superstore.silver.orders_enriched

    WHERE order_date IS NOT NULL

    GROUP BY CAST(DATE_TRUNC('MONTH', order_date) AS DATE)

),

sales_growth AS (

    SELECT
        *,

        LAG(total_sales, 1) OVER (
            ORDER BY sales_month
        ) AS previous_month_sales,

        LAG(total_sales, 12) OVER (
            ORDER BY sales_month
        ) AS previous_year_sales

    FROM monthly_sales

)

SELECT
    *,

    ROUND(
        TRY_DIVIDE(total_profit, total_sales) * 100,
        2
    ) AS profit_margin_pct,

    ROUND(
        TRY_DIVIDE(total_sales, total_orders),
        2
    ) AS average_order_value,

    ROUND(
        TRY_DIVIDE(
            total_sales - previous_month_sales,
            previous_month_sales
        ) * 100,
        2
    ) AS mom_growth_pct,

    ROUND(
        TRY_DIVIDE(
            total_sales - previous_year_sales,
            previous_year_sales
        ) * 100,
        2
    ) AS yoy_growth_pct

FROM sales_growth;