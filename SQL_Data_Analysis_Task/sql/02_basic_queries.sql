-- ============================================================================
--  PROJECT : Superstore Sales Data Analysis
--  FILE    : 02_basic_queries.sql
--  PURPOSE : Basic data exploration queries - SELECT, LIMIT, DISTINCT, COUNT
--  DATABASE: MySQL / SQLite
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. SELECT ALL : View every column for every row
-- ----------------------------------------------------------------------------
-- Business Use : Get a complete raw view of the dataset before any analysis.
--                Very useful for spotting obvious anomalies in the data.
-- ----------------------------------------------------------------------------
SELECT *
FROM orders;

-- Expected output : 9,994 rows x 21 columns

-- ----------------------------------------------------------------------------
-- 2. SELECT with LIMIT : Preview a subset of rows
-- ----------------------------------------------------------------------------
-- Business Use : Quickly inspect a sample of the table without loading the
--                entire dataset. Good for sanity-checking columns and values.
-- ----------------------------------------------------------------------------
SELECT *
FROM orders
LIMIT 20;

-- Expected output : First 20 rows

-- ----------------------------------------------------------------------------
-- 3. SELECT specific columns : Reduce output to only relevant fields
-- ----------------------------------------------------------------------------
-- Business Use : When we only need order, customer and sales information,
--                selecting specific columns makes the output readable and
--                focused.
-- ----------------------------------------------------------------------------
SELECT
    order_id,
    order_date,
    customer_name,
    segment,
    city,
    state,
    sales,
    profit
FROM orders
LIMIT 15;

-- ----------------------------------------------------------------------------
-- 4. DISTINCT : List unique values in a column
-- ----------------------------------------------------------------------------
-- Business Use : Understand the cardinality / diversity of categorical fields.
--                In this dataset we expect exactly 3 segments, 4 regions and
--                3 categories.
-- ----------------------------------------------------------------------------

-- 4.1 Distinct customer segments
SELECT DISTINCT segment
FROM orders;

-- Expected output : 3 rows (Consumer, Corporate, Home Office)

-- 4.2 Distinct regions
SELECT DISTINCT region
FROM orders;

-- Expected output : 4 rows (Central, East, South, West)

-- 4.3 Distinct product categories
SELECT DISTINCT category
FROM orders;

-- Expected output : 3 rows (Furniture, Office Supplies, Technology)

-- 4.4 Distinct ship modes
SELECT DISTINCT ship_mode
FROM orders;

-- Expected output : 4 rows (First Class, Second Class, Standard Class, Same Day)

-- 4.5 Count distinct customers
SELECT COUNT(DISTINCT customer_id) AS distinct_customer_count
FROM orders;

-- Expected output : 793 distinct customers

-- 4.6 Count distinct products
SELECT COUNT(DISTINCT product_id) AS distinct_product_count
FROM orders;

-- Expected output : 1,862 distinct products

-- ----------------------------------------------------------------------------
-- 5. COUNT(*): Count total number of records
-- ----------------------------------------------------------------------------
-- Business Use : Confirm the total record count matches the CSV row count
--                (9,994 order lines). This is our first data-quality check.
-- ----------------------------------------------------------------------------
SELECT COUNT(*) AS total_orders
FROM orders;

-- Expected output : 9,994

-- ----------------------------------------------------------------------------
-- 6. DESCRIBE : Show table structure
-- ----------------------------------------------------------------------------
-- Business Use : Document the schema - column names, data types, nullability.
--                Useful reference while writing further queries.
-- ----------------------------------------------------------------------------
DESCRIBE orders;

-- SQLite equivalent : PRAGMA table_info(orders);

-- ----------------------------------------------------------------------------
-- 7. Distribution of orders by ship mode
-- ----------------------------------------------------------------------------
-- Business Use : Understand which shipping modes customers choose most often.
--                Helps logistics / supply-chain planning.
-- ----------------------------------------------------------------------------
SELECT
    ship_mode,
    COUNT(*) AS order_count
FROM orders
GROUP BY ship_mode
ORDER BY order_count DESC;

-- Expected output : Standard Class ~5.9k, Second Class ~1.9k,
--                   First Class ~1.5k, Same Day ~0.5k