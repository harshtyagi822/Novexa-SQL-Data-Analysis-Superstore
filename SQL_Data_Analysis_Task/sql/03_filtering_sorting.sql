-- ============================================================================
--  PROJECT : Superstore Sales Data Analysis
--  FILE    : 03_filtering_sorting.sql
--  PURPOSE : Filtering (WHERE, AND, OR, IN, BETWEEN, LIKE, IS NULL)
--            and Sorting (ORDER BY ASC / DESC / multiple columns)
--  DATABASE: MySQL / SQLite
-- ============================================================================

-- ----------------------------------------------------------------------------
-- SECTION A : FILTERING WITH WHERE
-- ----------------------------------------------------------------------------

-- ----------------------------------------------------------------------------
-- A1. WHERE with AND : Orders in the West region with sales above $500
-- ----------------------------------------------------------------------------
-- Business Use : Find high-value orders in a specific region to identify
--                premium sales opportunities worth investigating.
-- ----------------------------------------------------------------------------
SELECT
    order_id,
    order_date,
    customer_name,
    region,
    sales
FROM orders
WHERE region = 'West'
  AND sales > 500
ORDER BY sales DESC;

-- Expected output : ~1,200 high-value West-region orders

-- ----------------------------------------------------------------------------
-- A2. WHERE with OR : Orders that are either Technology category OR from the
--                     Consumer segment
-- ----------------------------------------------------------------------------
-- Business Use : Merchandising teams may want to see all orders touching
--                either their flagship category or their biggest segment.
-- ----------------------------------------------------------------------------
SELECT
    order_id,
    category,
    segment,
    sales
FROM orders
WHERE category = 'Technology'
   OR segment  = 'Consumer'
ORDER BY sales DESC
LIMIT 15;

-- Expected output : 15 largest orders that are Technology OR Consumer

-- ----------------------------------------------------------------------------
-- A3. WHERE with AND + OR combined (parentheses to enforce priority)
-- ----------------------------------------------------------------------------
-- Business Use : Filter for Corporate / Home Office furniture orders above
--                $1,000 - a target list for a premium furnishing campaign.
-- ----------------------------------------------------------------------------
SELECT
    order_id,
    segment,
    category,
    sub_category,
    sales
FROM orders
WHERE segment IN ('Corporate', 'Home Office')
  AND category = 'Furniture'
  AND sales > 1000
ORDER BY sales DESC;

-- ----------------------------------------------------------------------------
-- A4. IN operator : Orders from specific regions only
-- ----------------------------------------------------------------------------
-- Business Use : When the list of allowed values is small and explicit,
--                IN is cleaner and more readable than multiple OR clauses.
-- ----------------------------------------------------------------------------
SELECT
    order_id,
    region,
    sales,
    profit
FROM orders
WHERE region IN ('East', 'Central')
ORDER BY sales DESC
LIMIT 20;

-- Expected output : 20 highest-sales orders from East or Central regions

-- ----------------------------------------------------------------------------
-- A5. BETWEEN operator : Orders placed between two dates
-- ----------------------------------------------------------------------------
-- Business Use : Analyze a specific quarter / campaign period.
-- ----------------------------------------------------------------------------
SELECT
    order_id,
    order_date,
    sales,
    profit
FROM orders
WHERE order_date BETWEEN '2017-01-01' AND '2017-03-31'
ORDER BY order_date;

-- Expected output : All Q1-2017 orders (~900 rows)

-- ----------------------------------------------------------------------------
-- A6. BETWEEN with numbers : Orders with sales between $100 and $250
-- ----------------------------------------------------------------------------
-- Business Use : Identify mid-ticket orders - a sweet spot for bundle offers.
-- ----------------------------------------------------------------------------
SELECT
    order_id,
    customer_name,
    sales
FROM orders
WHERE sales BETWEEN 100 AND 250
ORDER BY sales DESC
LIMIT 15;

-- Expected output : 15 largest mid-ticket orders

-- ----------------------------------------------------------------------------
-- A7. LIKE operator : Customers whose name starts with 'A'
-- ----------------------------------------------------------------------------
-- Business Use : Basic name-pattern search; useful for CRM / lookups.
-- ----------------------------------------------------------------------------
SELECT DISTINCT
    customer_id,
    customer_name
FROM orders
WHERE customer_name LIKE 'A%'
ORDER BY customer_name
LIMIT 20;

-- Expected output : Customers with names beginning with 'A'

-- ----------------------------------------------------------------------------
-- A8. LIKE with wildcards at both ends : Products containing 'Canon'
-- ----------------------------------------------------------------------------
-- Business Use : Find all product lines belonging to a particular brand
--                even when the brand is in the middle of the product name.
-- ----------------------------------------------------------------------------
SELECT DISTINCT
    product_id,
    product_name
FROM orders
WHERE product_name LIKE '%Canon%'
ORDER BY product_name;

-- Expected output : All Canon-branded products

-- ----------------------------------------------------------------------------
-- A9. LIKE underscore wildcard : 4-letter customer IDs starting with 'AB'
-- ----------------------------------------------------------------------------
-- Business Use : The underscore '_' matches exactly one character.
--                Pattern 'AB__' matches e.g. AB-17 and AB-08 style IDs.
-- ----------------------------------------------------------------------------
SELECT DISTINCT
    customer_id,
    customer_name
FROM orders
WHERE customer_id LIKE 'AB__%'
ORDER BY customer_id
LIMIT 10;

-- ----------------------------------------------------------------------------
-- A10. IS NULL : Check for missing postal codes (data quality check)
-- ----------------------------------------------------------------------------
-- Business Use : In a real dataset, missing geography fields would break
--                region-level analysis. Here we confirm the dataset is clean.
-- ----------------------------------------------------------------------------
SELECT
    order_id,
    customer_name,
    state,
    postal_code
FROM orders
WHERE postal_code IS NULL;

-- Expected output : 0 rows (dataset is clean - no missing ZIP codes)

-- ----------------------------------------------------------------------------
-- A11. IS NOT NULL : Opposite check - ensure data exists
-- ----------------------------------------------------------------------------
SELECT
    COUNT(*) AS orders_with_postal_codes
FROM orders
WHERE postal_code IS NOT NULL;

-- Expected output : 9,994 (every row has a postal code)

-- ----------------------------------------------------------------------------
-- SECTION B : SORTING WITH ORDER BY
-- ----------------------------------------------------------------------------

-- ----------------------------------------------------------------------------
-- B1. ORDER BY ascending (default) : Cheapest products first
-- ----------------------------------------------------------------------------
-- Business Use : Identify low-ticket items - candidates for promotions
--                or cross-selling with high-margin products.
-- ----------------------------------------------------------------------------
SELECT
    product_name,
    sales
FROM orders
ORDER BY sales ASC
LIMIT 10;

-- Expected output : 10 lowest-value order lines

-- ----------------------------------------------------------------------------
-- B2. ORDER BY descending : Most expensive products first
-- ----------------------------------------------------------------------------
-- Business Use : Spot the highest-revenue transactions on record.
-- ----------------------------------------------------------------------------
SELECT
    order_id,
    product_name,
    sales
FROM orders
ORDER BY sales DESC
LIMIT 10;

-- Expected output : 10 highest-value order lines (max ~$22,638)

-- ----------------------------------------------------------------------------
-- B3. ORDER BY on text column (alphabetical)
-- ----------------------------------------------------------------------------
-- Business Use : Alphabetical listing of customers helps build directories /
--                mailing lists.
-- ----------------------------------------------------------------------------
SELECT DISTINCT
    customer_name,
    city,
    state
FROM orders
ORDER BY customer_name ASC
LIMIT 20;

-- Expected output : First 20 customers alphabetically

-- ----------------------------------------------------------------------------
-- B4. Multiple column sorting : Sort by region, then by sales descending
-- ----------------------------------------------------------------------------
-- Business Use : Grouping the output by region while ranking within each
--                region - very common reporting pattern.
-- ----------------------------------------------------------------------------
SELECT
    order_id,
    region,
    sales
FROM orders
ORDER BY region ASC, sales DESC
LIMIT 25;

-- Expected output : 25 rows - Central first (highest sales first),
--                   then East, then South, then West

-- ----------------------------------------------------------------------------
-- B5. Multiple column sorting with dates : Recent orders first,
--     then largest sales first
-- ----------------------------------------------------------------------------
-- Business Use : Analytical teams often want "latest and largest first"
--                when scanning recent order activity.
-- ----------------------------------------------------------------------------
SELECT
    order_id,
    order_date,
    sales
FROM orders
ORDER BY order_date DESC, sales DESC
LIMIT 15;

-- Expected output : 15 most-recent, highest-value order lines

-- ----------------------------------------------------------------------------
-- B6. Sorting with calculated expression : Order by profit margin
-- ----------------------------------------------------------------------------
-- Business Use : Sorting by margin (profit/sales) reveals the most
--                efficient vs least efficient order lines.
-- ----------------------------------------------------------------------------
SELECT
    order_id,
    product_name,
    sales,
    profit,
    ROUND(profit / sales * 100, 2) AS profit_margin_pct
FROM orders
WHERE sales > 0
ORDER BY profit_margin_pct DESC
LIMIT 10;

-- Expected output : 10 order lines with the highest profit margin %