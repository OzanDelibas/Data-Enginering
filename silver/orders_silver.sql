CREATE OR REFRESH MATERIALIZED VIEW orders_silver
(
    CONSTRAINT valid_row_id
        EXPECT (row_id IS NOT NULL),

    CONSTRAINT valid_order_id
        EXPECT (order_id IS NOT NULL),

    CONSTRAINT valid_customer_id
        EXPECT (customer_id IS NOT NULL),

    CONSTRAINT valid_product_id
        EXPECT (product_id IS NOT NULL),

    CONSTRAINT valid_sales
        EXPECT (sales IS NOT NULL AND sales >= 0),

    CONSTRAINT valid_profit
        EXPECT (profit IS NOT NULL),

    CONSTRAINT valid_quantity
        EXPECT (quantity > 0),

    CONSTRAINT valid_discount
        EXPECT (discount BETWEEN 0 AND 1),

    CONSTRAINT valid_dates
        EXPECT (
            order_date IS NOT NULL
            AND ship_date IS NOT NULL
            AND ship_date >= order_date
        )
)

COMMENT 'Cleaned and validated Global Superstore order records.'

AS
SELECT
    TRY_CAST(row_id AS BIGINT) AS row_id,
    NULLIF(TRIM(order_id), '') AS order_id,

    TRY_CAST(order_date AS DATE) AS order_date,
    TRY_CAST(ship_date AS DATE) AS ship_date,

    TRIM(ship_mode) AS ship_mode,
    NULLIF(TRIM(customer_id), '') AS customer_id,
    TRIM(customer_name) AS customer_name,
    TRIM(segment) AS segment,
    TRIM(postal_code) AS postal_code,
    TRIM(city) AS city,
    TRIM(state) AS state,
    TRIM(country) AS country,
    TRIM(region) AS region,
    TRIM(market) AS market,

    NULLIF(TRIM(product_id), '') AS product_id,
    TRIM(category) AS category,
    TRIM(sub_category) AS sub_category,
    TRIM(product_name) AS product_name,

    TRY_CAST(sales AS DECIMAL(18,6)) AS sales,
    TRY_CAST(quantity AS INT) AS quantity,
    TRY_CAST(discount AS DECIMAL(10,6)) AS discount,
    TRY_CAST(profit AS DECIMAL(18,6)) AS profit,
    TRY_CAST(shipping_cost AS DECIMAL(18,6)) AS shipping_cost,

    TRIM(order_priority) AS order_priority,

    YEAR(TRY_CAST(order_date AS DATE)) AS order_year,
    MONTH(TRY_CAST(order_date AS DATE)) AS order_month,

    DATEDIFF(
        TRY_CAST(ship_date AS DATE),
        TRY_CAST(order_date AS DATE)
    ) AS shipping_days,

    source_file,
    ingestion_timestamp

FROM global_superstore.bronze.orders_bronze;

