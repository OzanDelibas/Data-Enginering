
CREATE OR REFRESH STREAMING TABLE people_bronze

COMMENT 'Raw regional manager records ingested from CSV files.'

AS
SELECT
    Person AS person,
    Region AS region,
    _metadata.file_name AS source_file,
    current_timestamp() AS ingestion_timestamp

FROM STREAM read_files(
    '/Volumes/global_superstore/raw/people/',
    format => 'csv',
    header => true,
    inferColumnTypes => false
);
