CREATE OR REFRESH STREAMING TABLE returns_bronze

COMMENT 'Raw returned order records ingested from CSV files.'

AS
SELECT
    Returned AS returned,
    `Order ID` AS order_id,
    Region AS region,
    _metadata.file_name AS source_file,
    current_timestamp() AS ingestion_timestamp

FROM STREAM read_files(
    '/Volumes/global_superstore/raw/returns/',
    format => 'csv',
    header => true,
    inferColumnTypes => false
);