CREATE OR REFRESH MATERIALIZED VIEW gold_category_performance

COMMENT 'Sales and profitability analysis by product category and subcategory.'

AS
SELECT
    category,
    sub_category,

    SUM(sales) AS total_sales,

    SUM(profit) AS total_profit,

    COUNT(DISTINCT order_id, region) AS total_orders,

    COUNT(DISTINCT product_id) AS total_products,

    SUM(quantity) AS total_quantity,

    ROUND(
        TRY_DIVIDE(SUM(profit), SUM(sales)) * 100,
        2
    ) AS profit_margin_pct,

    ROUND(AVG(discount) * 100, 2) AS avg_discount_pct,

    ROUND(
        TRY_DIVIDE(SUM(sales), SUM(quantity)),
        2
    ) AS average_selling_price,

    ROUND(
        TRY_DIVIDE(
            SUM(sales),
            SUM(SUM(sales)) OVER ()
        ) * 100,
        2
    ) AS sales_contribution_pct

FROM global_superstore.silver.orders_enriched

GROUP BY category, sub_category;