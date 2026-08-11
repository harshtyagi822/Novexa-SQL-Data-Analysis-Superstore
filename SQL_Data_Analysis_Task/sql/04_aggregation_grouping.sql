-- ============================================================================
--  PROJECT : Superstore Sales Data Analysis
--  FILE    : 04_aggregation_grouping.sql
--  PURPOSE : Aggregate functions (SUM, AVG, MAX, MIN, COUNT) and
--            GROUP BY / HAVING clauses
--  DATABASE: MySQL / SQLite
-- ============================================================================

-- ----------------------------------------------------------------------------
-- SECTION A : AGGREGATE FUNCTIONS
-- ----------------------------------------------------------------------------

-- ----------------------------------------------------------------------------
-- A1. SUM(Sales) : Total revenue across the entire dataset
-- ----------------------------------------------------------------------------
-- Business Use : The headline number for the business - total revenue over
--                the 4-year period (2014-2017).
-- ----------------------------------------------------------------------------
SELECT
    ROUND(SUM(sales), 2) AS total_sales
FROM orders;

-- Expected output : ~$2,297,200 (2.29 Million USD)

-- ----------------------------------------------------------------------------
-- A2. AVG(Sales) : Average value of a single order line
-- ----------------------------------------------------------------------------
-- Business Use : Understand the typical order-line value. Useful for setting
--                free-shipping thresholds or basket-size targets.
-- ----------------------------------------------------------------------------
SELECT
    ROUND(AVG(sales), 2) AS average_sales
FROM orders;

-- Expected output : ~$229.86 per order line

-- ----------------------------------------------------------------------------
-- A3. AVG(Profit) : Average profit per order line
-- ----------------------------------------------------------------------------
-- Business Use : See how profitable a typical line is after discount and costs.
-- ----------------------------------------------------------------------------
SELECT
    ROUND(AVG(profit), 2) AS average_profit
FROM orders;

-- Expected output : ~$28.66 per order line

-- ----------------------------------------------------------------------------
-- A4. MAX(Sales) : Highest single order-line value
-- ----------------------------------------------------------------------------
-- Business Use : Identify the largest transaction on record - often a
--                flagship deal worth investigating.
-- ----------------------------------------------------------------------------
SELECT
    MAX(sales) AS max_sales
FROM orders;

-- Expected output : ~$22,638.48

-- ----------------------------------------------------------------------------
-- A5. MIN(Sales) : Lowest single order-line value
-- ----------------------------------------------------------------------------
-- Business Use : Identify the smallest transaction - useful for understanding
--                the lower bound of the order distribution.
-- ----------------------------------------------------------------------------
SELECT
    MIN(sales) AS min_sales
FROM orders;

-- Expected output : ~$0.44

-- ----------------------------------------------------------------------------
-- A6. COUNT(Order_ID) : Count of order lines
-- ----------------------------------------------------------------------------
-- Business Use : Total number of order lines in the dataset.
-- ----------------------------------------------------------------------------
SELECT
    COUNT(order_id) AS order_line_count
FROM orders;

-- Expected output : 9,994

-- ----------------------------------------------------------------------------
-- A7. Multiple aggregates in one query : Summary statistics
-- ----------------------------------------------------------------------------
-- Business Use : One consolidated "dashboard" query for quick executive view.
-- ----------------------------------------------------------------------------
SELECT
    COUNT(order_id)                          AS total_orders,
    ROUND(SUM(sales), 2)                     AS total_sales,
    ROUND(AVG(sales), 2)                     AS avg_sales,
    ROUND(SUM(profit), 2)                    AS total_profit,
    ROUND(AVG(profit), 2)                    AS avg_profit,
    MAX(sales)                               AS max_sales,
    MIN(sales)                               AS min_sales,
    ROUND(AVG(discount), 4)                  AS avg_discount
FROM orders;

-- ----------------------------------------------------------------------------
-- A8. Aggregate with WHERE : Total sales for the Technology category only
-- ----------------------------------------------------------------------------
-- Business Use : Compare category-level contribution to overall revenue.
-- ----------------------------------------------------------------------------
SELECT
    ROUND(SUM(sales), 2) AS technology_total_sales
FROM orders
WHERE category = 'Technology';

-- Expected output : ~$836,154

-- ----------------------------------------------------------------------------
-- SECTION B : GROUP BY
-- ----------------------------------------------------------------------------

-- ----------------------------------------------------------------------------
-- B1. Sales by Category
-- ----------------------------------------------------------------------------
-- Business Use : See which of the 3 categories drives the most revenue.
-- ----------------------------------------------------------------------------
SELECT
    category,
    ROUND(SUM(sales), 2) AS total_sales,
    COUNT(*)             AS order_count
FROM orders
GROUP BY category
ORDER BY total_sales DESC;

-- Expected output : Technology > Office Supplies > Furniture

-- ----------------------------------------------------------------------------
-- B2. Sales by Sub-Category
-- ----------------------------------------------------------------------------
-- Business Use : Finer granularity - which sub-category is the revenue king.
-- ----------------------------------------------------------------------------
SELECT
    sub_category,
    ROUND(SUM(sales), 2) AS total_sales
FROM orders
GROUP BY sub_category
ORDER BY total_sales DESC;

-- Expected output : Phones ~$330k > Chairs ~$328k > Storage ~$223k ...

-- ----------------------------------------------------------------------------
-- B3. Sales by Region
-- ----------------------------------------------------------------------------
-- Business Use : Regional revenue ranking - where growth should be focused.
-- ----------------------------------------------------------------------------
SELECT
    region,
    ROUND(SUM(sales), 2) AS total_sales
FROM orders
GROUP BY region
ORDER BY total_sales DESC;

-- Expected output : West > East > Central > South

-- ----------------------------------------------------------------------------
-- B4. Sales by Segment
-- ----------------------------------------------------------------------------
-- Business Use : Segment contribution - Consumer is historically the largest.
-- ----------------------------------------------------------------------------
SELECT
    segment,
    ROUND(SUM(sales), 2) AS total_sales
FROM orders
GROUP BY segment
ORDER BY total_sales DESC;

-- Expected output : Consumer > Corporate > Home Office

-- ----------------------------------------------------------------------------
-- B5. Profit by Category
-- ----------------------------------------------------------------------------
-- Business Use : Revenue ranking alone is not enough - profit tells us which
--                category actually earns money for the business.
-- ----------------------------------------------------------------------------
SELECT
    category,
    ROUND(SUM(profit), 2) AS total_profit
FROM orders
GROUP BY category
ORDER BY total_profit DESC;

-- Expected output : Technology (~$145k) > Office Supplies (~$122k) >
--                   Furniture (negative ~ -$18k)

-- ----------------------------------------------------------------------------
-- B6. Average Discount by Region
-- ----------------------------------------------------------------------------
-- Business Use : Which regions give the most discounts? Correlates with
--                discount-driven sales and lower margins.
-- ----------------------------------------------------------------------------
SELECT
    region,
    ROUND(AVG(discount), 4) AS avg_discount
FROM orders
GROUP BY region
ORDER BY avg_discount DESC;

-- Expected output : Central ~7.6% > South ~7.4% > East ~7.0% > West ~6.8%

-- ----------------------------------------------------------------------------
-- B7. Multiple GROUP BY columns : Sales & Profit by Category and Region
-- ----------------------------------------------------------------------------
-- Business Use : Cross-tab analysis - see which region drives profit or loss
--                within each category (e.g. Furniture in Central is a loss).
-- ----------------------------------------------------------------------------
SELECT
    category,
    region,
    ROUND(SUM(sales), 2)  AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM orders
GROUP BY category, region
ORDER BY category, total_profit;

-- ----------------------------------------------------------------------------
-- SECTION C : HAVING
-- ----------------------------------------------------------------------------

-- ----------------------------------------------------------------------------
-- C1. Categories with sales greater than a threshold (e.g. $500,000)
-- ----------------------------------------------------------------------------
-- Business Use : HAVING filters groups AFTER aggregation. Only categories
--                exceeding half a million in revenue are shown.
-- ----------------------------------------------------------------------------
SELECT
    category,
    ROUND(SUM(sales), 2) AS total_sales
FROM orders
GROUP BY category
HAVING SUM(sales) > 500000
ORDER BY total_sales DESC;

-- Expected output : All 3 categories exceed $500k, shown in descending order

-- ----------------------------------------------------------------------------
-- C2. Regions with average profit greater than a threshold (e.g. $25)
-- ----------------------------------------------------------------------------
-- Business Use : Only regions with strong average profitability appear -
--                filters out weak regions from the report.
-- ----------------------------------------------------------------------------
SELECT
    region,
    ROUND(AVG(profit), 2) AS avg_profit
FROM orders
GROUP BY region
HAVING AVG(profit) > 25
ORDER BY avg_profit DESC;

-- Expected output : West and East regions (avg profit > $25)

-- ----------------------------------------------------------------------------
-- C3. Sub-categories whose total profit is NEGATIVE (loss-making)
-- ----------------------------------------------------------------------------
-- Business Use : Identify sub-categories that are structurally unprofitable.
-- ----------------------------------------------------------------------------
SELECT
    sub_category,
    ROUND(SUM(profit), 2) AS total_profit
FROM orders
GROUP BY sub_category
HAVING SUM(profit) < 0
ORDER BY total_profit ASC;

-- Expected output : Tables, Bookcases, Supplies are loss-making sub-categories

-- ----------------------------------------------------------------------------
-- C4. HAVING vs WHERE comparison : WHERE filters rows, HAVING filters groups
-- ----------------------------------------------------------------------------
-- Business Use : WHERE removes rows first (e.g. only 2017), then HAVING
--                filters the aggregated groups. This ordering matters.
-- ----------------------------------------------------------------------------
SELECT
    region,
    ROUND(SUM(sales), 2) AS total_sales_2017
FROM orders
WHERE YEAR(order_date) = 2017            -- STEP 1 : filter rows
GROUP BY region
HAVING SUM(sales) > 200000              -- STEP 2 : filter groups
ORDER BY total_sales_2017 DESC;

-- SQLite note: use strftime('%Y', order_date) = '2017' instead of YEAR()