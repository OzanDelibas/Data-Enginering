CREATE OR REFRESH MATERIALIZED VIEW returns_silver
(
    CONSTRAINT valid_order_id
        EXPECT (order_id IS NOT NULL),

    CONSTRAINT valid_return_status
        EXPECT (returned IS NOT NULL AND returned IN ('YES', 'NO')),

    CONSTRAINT valid_region
        EXPECT (region IS NOT NULL)
)

COMMENT 'Cleaned and validated product return records.'

AS
SELECT
    NULLIF(TRIM(order_id), '') AS order_id,
    UPPER(TRIM(returned)) AS returned,
    NULLIF(TRIM(region), '') AS region,

    source_file,
    ingestion_timestamp

FROM global_superstore.bronze.returns_bronze;