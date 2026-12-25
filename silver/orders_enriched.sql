
CREATE OR REFRESH MATERIALIZED VIEW orders_enriched

COMMENT 'Enriched orders with return status and regional manager information.'

AS
SELECT
    o.*,

    COALESCE(r.returned, 'NO') AS returned,

    CASE
        WHEN r.returned = 'YES' THEN 1
        ELSE 0
    END AS return_flag,

    p.regional_manager

FROM global_superstore.silver.orders_silver AS o

LEFT JOIN global_superstore.silver.returns_silver AS r
    ON o.order_id = r.order_id
    AND o.region = r.region

LEFT JOIN global_superstore.silver.people_silver AS p
    ON o.region = p.region;