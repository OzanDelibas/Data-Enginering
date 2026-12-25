CREATE OR REFRESH MATERIALIZED VIEW gold_returns_analysis

COMMENT 'Order return rates and returned-order sales by region.'

AS

WITH return_summary AS (

    SELECT
        region,

        COUNT(DISTINCT order_id, region) AS total_orders,

        COUNT(DISTINCT
            CASE WHEN return_flag = 1 THEN order_id END,
            CASE WHEN return_flag = 1 THEN region END
        ) AS returned_orders,

        SUM(sales) AS total_sales,

        SUM(
            CASE
                WHEN return_flag = 1 THEN sales
                ELSE 0
            END
        ) AS returned_order_sales

    FROM global_superstore.silver.orders_enriched

    GROUP BY region

)

SELECT
    *,

    total_orders - returned_orders AS non_returned_orders,

    ROUND(
        TRY_DIVIDE(returned_orders, total_orders) * 100,
        2
    ) AS return_rate_pct,

    ROUND(
        TRY_DIVIDE(returned_order_sales, total_sales) * 100,
        2
    ) AS returned_sales_pct

FROM return_summary;