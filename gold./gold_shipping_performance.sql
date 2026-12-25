CREATE OR REFRESH MATERIALIZED VIEW gold_shipping_performance

COMMENT 'Shipping cost and processing performance by shipping mode.'

AS
SELECT
    ship_mode,

    COUNT(DISTINCT order_id, region) AS total_orders,

    COUNT(*) AS total_order_lines,

    SUM(sales) AS total_sales,

    SUM(profit) AS total_profit,

    SUM(shipping_cost) AS total_shipping_cost,

    ROUND(AVG(shipping_days), 2) AS avg_shipping_days_per_line,

    MIN(shipping_days) AS min_shipping_days,

    MAX(shipping_days) AS max_shipping_days,

    ROUND(
        TRY_DIVIDE(
            SUM(shipping_cost),
            COUNT(DISTINCT order_id, region)
        ),
        2
    ) AS avg_shipping_cost_per_order,

    ROUND(
        TRY_DIVIDE(SUM(profit), SUM(sales)) * 100,
        2
    ) AS profit_margin_pct

FROM global_superstore.silver.orders_enriched

GROUP BY ship_mode;