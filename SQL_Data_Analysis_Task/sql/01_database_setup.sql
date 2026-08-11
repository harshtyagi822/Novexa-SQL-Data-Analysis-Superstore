-- ============================================================================
--  PROJECT : Superstore Sales Data Analysis
--  FILE    : 01_database_setup.sql
--  PURPOSE : Create the database, table schema, import the CSV dataset,
--            and verify the successful import.
--  DATABASE: MySQL (also compatible with SQLite where noted)
-- ============================================================================

-- ----------------------------------------------------------------------------
-- STEP 1 : CREATE THE DATABASE
-- ----------------------------------------------------------------------------

-- Create the database if it does not already exist
CREATE DATABASE IF NOT EXISTS superstore_analysis;

-- Switch to / use the newly created database
USE superstore_analysis;

-- ----------------------------------------------------------------------------
-- STEP 2 : CREATE THE TABLE WITH APPROPRIATE DATA TYPES
-- ----------------------------------------------------------------------------
-- The table mirrors the columns of the Superstore CSV dataset.
-- Data types are carefully chosen to match each column's nature:
--   - Identifiers / text   -> VARCHAR
--   - Date fields          -> DATE (converted from MM/DD/YYYY)
--   - Numeric measures     -> DECIMAL for money, INT for quantities
-- ----------------------------------------------------------------------------

DROP TABLE IF EXISTS orders;

CREATE TABLE orders (
    row_id        INT UNSIGNED NOT NULL AUTO_INCREMENT,  -- Unique row identifier
    order_id      VARCHAR(20)  NOT NULL,                 -- Unique order reference
    order_date    DATE         NOT NULL,                 -- Date the order was placed
    ship_date     DATE         NOT NULL,                 -- Date the order was shipped
    ship_mode     VARCHAR(30)  NOT NULL,                 -- Shipping class (e.g. Standard Class)
    customer_id   VARCHAR(20)  NOT NULL,                 -- Customer identifier
    customer_name VARCHAR(80)  NOT NULL,                 -- Customer full name
    segment       VARCHAR(30)  NOT NULL,                 -- Customer segment (Consumer/Corporate/Home Office)
    country       VARCHAR(50)  NOT NULL,                 -- Country (all USA in this dataset)
    city          VARCHAR(80)  NOT NULL,                 -- Customer city
    state         VARCHAR(50)  NOT NULL,                 -- Customer state
    postal_code   VARCHAR(10)  NULL,                     -- Postal / ZIP code (some rows may be blank)
    region        VARCHAR(30)  NOT NULL,                 -- Sales region (Central/East/South/West)
    product_id    VARCHAR(40)  NOT NULL,                 -- Product identifier
    category      VARCHAR(40)  NOT NULL,                 -- Product category
    sub_category  VARCHAR(40)  NOT NULL,                 -- Product sub-category
    product_name  VARCHAR(200) NOT NULL,                 -- Product description
    sales         DECIMAL(10,4) NOT NULL,                -- Sales amount in USD
    quantity      INT          NOT NULL,                 -- Number of units sold
    discount      DECIMAL(4,2) NOT NULL DEFAULT 0,       -- Discount applied (0 to 1)
    profit        DECIMAL(10,4) NOT NULL,                -- Profit amount in USD
    PRIMARY KEY (row_id)
);

-- ----------------------------------------------------------------------------
-- STEP 3 : IMPORT THE CSV DATASET
-- ----------------------------------------------------------------------------
-- MySQL syntax:
--   LOAD DATA INFILE ... INTO TABLE orders
--   FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
--   LINES TERMINATED BY '\n' IGNORE 1 LINES
--   (columns mapped in CSV order; dates converted with STR_TO_DATE)
--
-- NOTE:
--   * Update the path below to match your local machine's location of
--     superstore.csv before running.
--   * For MySQL, the file must be in the secure_file_priv directory, or you
--     may use the client-side LOAD DATA LOCAL INFILE variant.
--   * For SQLite, use the .import command instead (see README.md).
-- ----------------------------------------------------------------------------

LOAD DATA LOCAL INFILE 'C:/path/to/SQL_Data_Analysis_Task/dataset/superstore.csv'
INTO TABLE orders
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
    row_id, order_id,
    @order_date, @ship_date, ship_mode,
    customer_id, customer_name, segment, country, city, state,
    @postal_code, region, product_id, category, sub_category, product_name,
    sales, quantity, discount, profit
)
SET
    order_date  = STR_TO_DATE(@order_date, '%m/%d/%Y'),
    ship_date   = STR_TO_DATE(@ship_date, '%m/%d/%Y'),
    postal_code = NULLIF(@postal_code, '')
;

-- ----------------------------------------------------------------------------
-- STEP 4 : VERIFY THE IMPORT
-- ----------------------------------------------------------------------------

-- 4.1 Total number of rows imported (expected: 9,994 order lines)
SELECT COUNT(*) AS total_rows_imported
FROM orders;

-- 4.2 Preview the first 10 rows to confirm the data looks correct
SELECT *
FROM orders
LIMIT 10;

-- 4.3 Confirm no NULLs exist in critical business columns
SELECT
    COUNT(*)                                   AS total_rows,
    SUM(order_id IS NULL)                      AS null_order_ids,
    SUM(order_date IS NULL)                    AS null_order_dates,
    SUM(sales IS NULL)                         AS null_sales,
    SUM(profit IS NULL)                        AS null_profit
FROM orders;

-- 4.4 Show the table structure (MySQL)
DESCRIBE orders;