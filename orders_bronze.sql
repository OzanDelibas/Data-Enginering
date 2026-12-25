CREATE OR REFRESH STREAMING TABLE orders_bronze

COMMENT 'Raw Global Superstore order records ingested from CSV files.'

AS
SELECT
    `Row ID` AS row_id,
    `Order ID` AS order_id,
    `Order Date` AS order_date,
    `Ship Date` AS ship_date,
    `Ship Mode` AS ship_mode,
    `Customer ID` AS customer_id,
    `Customer Name` AS customer_name,
    Segment AS segment,
    `Postal Code` AS postal_code,
    City AS city,
    State AS state,
    Country AS country,
    Region AS region,
    Market AS market,
    `Product ID` AS product_id,
    Category AS category,
    `Sub-Category` AS sub_category,
    `Product Name` AS product_name,
    Sales AS sales,
    Quantity AS quantity,
    Discount AS discount,
    Profit AS profit,
    `Shipping Cost` AS shipping_cost,
    `Order Priority` AS order_priority,
    _metadata.file_name AS source_file,
    current_timestamp() AS ingestion_timestamp

FROM STREAM read_files(
    '/Volumes/global_superstore/raw/orders/',
    format => 'csv',
    header => true,
    inferColumnTypes => false
);


C