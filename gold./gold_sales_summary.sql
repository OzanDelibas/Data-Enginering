CREATE OR REFRESH MATERIALIZED VIEW gold_sales_summary

COMMENT 'Overall retail sales and profitability metrics.'

AS
SELECT
    SUM(sales) AS total_sales,

    SUM(profit) AS total_profit,

    COUNT(DISTINCT order_id, region) AS total_orders,

    COUNT(*) AS total_order_lines,

    COUNT(DISTINCT customer_id) AS total_customers,

    SUM(quantity) AS total_quantity,

    ROUND(
        TRY_DIVIDE(SUM(profit), SUM(sales)) * 100,
        2
    ) AS profit_margin_pct,

    ROUND(
        TRY_DIVIDE(
            SUM(sales),
            COUNT(DISTINCT order_id, region)
        ),
        2
    ) AS average_order_value,

    ROUND(AVG(shipping_days), 2) AS avg_shipping_days_per_line

FROM global_superstore.silver.orders_enriched;