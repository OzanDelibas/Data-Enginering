CREATE OR REFRESH MATERIALIZED VIEW gold_regional_performance

COMMENT 'Regional sales, profitability and order performance.'

AS
SELECT
    region,

    SUM(sales) AS total_sales,

    SUM(profit) AS total_profit,

    COUNT(DISTINCT order_id, region) AS total_orders,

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

    ROUND(
        TRY_DIVIDE(
            SUM(sales),
            SUM(SUM(sales)) OVER ()
        ) * 100,
        2
    ) AS sales_contribution_pct

FROM global_superstore.silver.orders_enriched

GROUP BY region;