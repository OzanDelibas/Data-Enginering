
CREATE OR REFRESH MATERIALIZED VIEW people_silver
(
    CONSTRAINT valid_manager
        EXPECT (regional_manager IS NOT NULL),

    CONSTRAINT valid_region
        EXPECT (region IS NOT NULL)
)

COMMENT 'Cleaned regional manager information.'

AS
SELECT
    NULLIF(TRIM(person), '') AS regional_manager,
    NULLIF(TRIM(region), '') AS region,

    source_file,
    ingestion_timestamp

FROM global_superstore.bronze.people_bronze;
