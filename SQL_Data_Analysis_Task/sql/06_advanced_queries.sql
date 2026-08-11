-- ============================================================================
--  PROJECT : Superstore Sales Data Analysis
--  FILE    : 06_advanced_queries.sql
--  PURPOSE : Advanced SQL - Subqueries, CASE, Window Functions (RANK,
--            DENSE_RANK), CTEs, Running Totals, Within-Category Ranking
--  DATABASE: MySQL 8+ / SQLite 3.25+
-- ============================================================================

-- ----------------------------------------------------------------------------
-- SECTION A : SUBQUERIES
-- ----------------------------------------------------------------------------

-- ----------------------------------------------------------------------------
-- A1. Scalar subquery : Orders above the overall average sales
-- ----------------------------------------------------------------------------
-- Business Use : Flag "above-average" order lines - typically 30-40% of the
--                orders but 60-70% of the revenue.
-- ----------------------------------------------------------------------------
SELECT
    order_id,
    product_name,
    sales
FROM orders
WHERE sales > (SELECT AVG(sales) FROM orders)
ORDER BY sales DESC;

-- Expected output : ~2,600 above-average order lines

-- ----------------------------------------------------------------------------
-- A2. Subquery in SELECT : Each category's share of total sales
-- ----------------------------------------------------------------------------
-- Business Use : Category contribution % without a join - clean one-line
--                calculation inside the SELECT clause.
-- ----------------------------------------------------------------------------
SELECT
    category,
    ROUND(SUM(sales), 2)                                    AS total_sales,
    ROUND(SUM(sales) * 100.0 /
          (SELECT SUM(sales) FROM orders), 2)               AS share_pct
FROM orders
GROUP BY category
ORDER BY total_sales DESC;

-- Expected output : Technology ~36.4%, Office Supplies ~32.1%, Furniture ~31.5%

-- ----------------------------------------------------------------------------
-- A3. Subquery in FROM (derived table) : Profitable regions over threshold
-- ----------------------------------------------------------------------------
-- Business Use : Built a derived table first, then query it - a pattern used
--                heavily in reporting pipelines.
-- ----------------------------------------------------------------------------
SELECT *
FROM (
    SELECT
        region,
        ROUND(SUM(sales), 2)  AS total_sales,
        ROUND(SUM(profit), 2) AS total_profit
    FROM orders
    GROUP BY region
) AS region_summary
WHERE total_profit > 20000
ORDER BY total_profit DESC;

-- Expected output : East, West regions (both profitable > $20k)

-- ----------------------------------------------------------------------------
-- A4. Correlated subquery : Orders above region-wise average sales
-- ----------------------------------------------------------------------------
-- Business Use : Compares each order against ITS OWN region's average,
--                revealing relative over-performance within the region.
-- ----------------------------------------------------------------------------
SELECT
    o1.order_id,
    o1.region,
    o1.sales,
    ROUND((SELECT AVG(o2.sales)
           FROM orders o2
           WHERE o2.region = o1.region), 2) AS region_avg_sales
FROM orders o1
WHERE o1.sales > (SELECT AVG(o2.sales)
                  FROM orders o2
                  WHERE o2.region = o1.region)
ORDER BY o1.sales DESC
LIMIT 15;

-- Expected output : 15 order lines above their region's average

-- ----------------------------------------------------------------------------
-- SECTION B : CASE STATEMENTS
-- ----------------------------------------------------------------------------

-- ----------------------------------------------------------------------------
-- B1. CASE for categorising sales values (Low / Medium / High / Premium)
-- ----------------------------------------------------------------------------
-- Business Use : Bucketing orders by value is the foundation for tiered
--                customer and product strategies.
-- ----------------------------------------------------------------------------
SELECT
    order_id,
    sales,
    CASE
        WHEN sales < 100        THEN 'Low'
        WHEN sales < 500        THEN 'Medium'
        WHEN sales < 1500       THEN 'High'
        ELSE                         'Premium'
    END AS sales_tier
FROM orders
ORDER BY sales DESC
LIMIT 20;

-- ----------------------------------------------------------------------------
-- B2. CASE with aggregate : Count orders in each sales tier
-- ----------------------------------------------------------------------------
-- Business Use : See the full distribution of order sizes at a glance.
-- ----------------------------------------------------------------------------
SELECT
    CASE
        WHEN sales < 100        THEN 'Low'
        WHEN sales < 500        THEN 'Medium'
        WHEN sales < 1500       THEN 'High'
        ELSE                         'Premium'
    END                      AS sales_tier,
    COUNT(*)                 AS order_count,
    ROUND(SUM(sales), 2)     AS tier_total_sales
FROM orders
GROUP BY sales_tier
ORDER BY MIN(sales);

-- Expected output : Most orders are 'Low' (<$100), but 'Premium' contributes
--                   disproportionately to revenue

-- ----------------------------------------------------------------------------
-- SECTION C : WINDOW FUNCTIONS
-- ----------------------------------------------------------------------------

-- ----------------------------------------------------------------------------
-- C1. RANK() : Top products by sales overall
-- ----------------------------------------------------------------------------
-- Business Use : RANK gives ties the same rank and SKIPS numbers after ties.
-- ----------------------------------------------------------------------------
SELECT
    product_name,
    ROUND(SUM(sales), 2) AS total_sales,
    RANK() OVER (ORDER BY SUM(sales) DESC) AS sales_rank
FROM orders
GROUP BY product_name
ORDER BY sales_rank
LIMIT 10;

-- Expected output : Canon imageCLASS 2200 = rank 1

-- ----------------------------------------------------------------------------
-- C2. DENSE_RANK() : Top products by profit
-- ----------------------------------------------------------------------------
-- Business Use : DENSE_RANK does NOT skip numbers after ties - useful when
--                we want a compact 1-2-3 ranking for a "Top N" board.
-- ----------------------------------------------------------------------------
SELECT
    product_name,
    ROUND(SUM(profit), 2) AS total_profit,
    DENSE_RANK() OVER (ORDER BY SUM(profit) DESC) AS profit_rank
FROM orders
GROUP BY product_name
ORDER BY profit_rank
LIMIT 10;

-- Expected output : Canon imageCLASS 2200 = dense_rank 1

-- ----------------------------------------------------------------------------
-- C3. ROW_NUMBER() : Always unique sequential numbers
-- ----------------------------------------------------------------------------
-- Business Use : Useful for pagination (LIMIT/OFFSET) or de-duplication.
-- ----------------------------------------------------------------------------
SELECT
    order_id,
    sales,
    ROW_NUMBER() OVER (ORDER BY sales DESC) AS row_num
FROM orders
ORDER BY row_num
LIMIT 10;

-- Expected output : 10 rows numbered 1-10 in descending sales order

-- ----------------------------------------------------------------------------
-- C4. RANK vs DENSE_RANK demonstration : Compare the two on the same data
-- ----------------------------------------------------------------------------
-- Business Use : Direct side-by-side comparison shows WHEN they diverge
--                (i.e. when ties exist).
-- ----------------------------------------------------------------------------
WITH product_sales AS (
    SELECT
        product_name,
        ROUND(SUM(sales), 2) AS total_sales
    FROM orders
    GROUP BY product_name
)
SELECT
    product_name,
    total_sales,
    RANK()       OVER (ORDER BY total_sales DESC) AS rank_value,
    DENSE_RANK() OVER (ORDER BY total_sales DESC) AS dense_rank_value
FROM product_sales
ORDER BY total_sales DESC
LIMIT 15;

-- ----------------------------------------------------------------------------
-- SECTION D : COMMON TABLE EXPRESSIONS (CTEs)
-- ----------------------------------------------------------------------------

-- ----------------------------------------------------------------------------
-- D1. CTE : Region-level summary, then filter with a second query
-- ----------------------------------------------------------------------------
-- Business Use : CTEs make multi-step analysis readable and re-usable.
--                Trading as the "WITH" clause.
-- ----------------------------------------------------------------------------
WITH region_stats AS (
    SELECT
        region,
        ROUND(SUM(sales), 2)  AS total_sales,
        ROUND(SUM(profit), 2) AS total_profit,
        COUNT(*)              AS order_count
    FROM orders
    GROUP BY region
)
SELECT
    region,
    total_sales,
    total_profit,
    order_count,
    ROUND(total_profit / total_sales * 100, 2) AS profit_margin_pct
FROM region_stats
ORDER BY total_sales DESC;

-- ----------------------------------------------------------------------------
-- D2. CTE : Top-performing product in each category
-- ----------------------------------------------------------------------------
-- Business Use : Combination of CTE + window function - the classic
--                "group-wise maximum" pattern used in real analyst work.
-- ----------------------------------------------------------------------------
WITH ranked_products AS (
    SELECT
        category,
        product_name,
        ROUND(SUM(sales), 2) AS total_sales,
        ROW_NUMBER() OVER (PARTITION BY category
                           ORDER BY SUM(sales) DESC) AS product_rank
    FROM orders
    GROUP BY category, product_name
)
SELECT
    category,
    product_name,
    total_sales
FROM ranked_products
WHERE product_rank = 1
ORDER BY total_sales DESC;

-- Expected output : 1 top product for each of the 3 categories

-- ----------------------------------------------------------------------------
-- D3. CTE with multiple CTEs : Sales + profit summary joined together
-- ----------------------------------------------------------------------------
-- Business Use : Break complex logic into small named pieces - much easier
--                to debug, test and explain in an interview.
-- ----------------------------------------------------------------------------
WITH sales_summary AS (
    SELECT
        category,
        ROUND(SUM(sales), 2) AS total_sales
    FROM orders
    GROUP BY category
),
profit_summary AS (
    SELECT
        category,
        ROUND(SUM(profit), 2) AS total_profit
    FROM orders
    GROUP BY category
)
SELECT
    s.category,
    s.total_sales,
    p.total_profit,
    ROUND(p.total_profit / s.total_sales * 100, 2) AS profit_margin_pct
FROM sales_summary  s
JOIN profit_summary p ON s.category = p.category
ORDER BY p.total_profit DESC;

-- ----------------------------------------------------------------------------
-- SECTION E : RUNNING TOTALS & ADVANCED ANALYSIS
-- ----------------------------------------------------------------------------

-- ----------------------------------------------------------------------------
-- E1. RUNNING TOTAL OF SALES over time (by month)
-- ----------------------------------------------------------------------------
-- Business Use : Running totals show cumulative revenue - how the year
--                builds up. Essential for YTD dashboards.
-- ----------------------------------------------------------------------------
WITH monthly_sales AS (
    SELECT
        DATE_FORMAT(order_date, '%Y-%m') AS sales_month,
        ROUND(SUM(sales), 2)             AS monthly_sales
    FROM orders
    GROUP BY DATE_FORMAT(order_date, '%Y-%m')
)
SELECT
    sales_month,
    monthly_sales,
    ROUND(SUM(monthly_sales) OVER (ORDER BY sales_month), 2) AS running_total_sales
FROM monthly_sales
ORDER BY sales_month;

-- SQLite note: use strftime('%Y-%m', order_date) instead of DATE_FORMAT

-- Expected output : 48 month rows, each accumulating towards ~$2.29M

-- ----------------------------------------------------------------------------
-- E2. RANKING PRODUCTS WITHIN CATEGORIES
-- ----------------------------------------------------------------------------
-- Business Use : The "Top 5 per category" report is a classic interviewer
--                favourite and a real dashboard need.
-- ----------------------------------------------------------------------------
WITH ranked_products AS (
    SELECT
        category,
        sub_category,
        product_name,
        ROUND(SUM(sales), 2) AS total_sales,
        ROW_NUMBER() OVER (PARTITION BY category
                           ORDER BY SUM(sales) DESC) AS sales_rank
    FROM orders
    GROUP BY category, sub_category, product_name
)
SELECT
    category,
    sub_category,
    product_name,
    total_sales,
    sales_rank
FROM ranked_products
WHERE sales_rank <= 5
ORDER BY category, sales_rank;

-- Expected output : Top 5 products per category (15 rows total)

-- ----------------------------------------------------------------------------
-- E3. YEAR-OVER-YEAR GROWTH using LAG
-- ----------------------------------------------------------------------------
-- Business Use : LAG() lets us compare each year with the previous one -
--                directly measuring growth rate.
-- ----------------------------------------------------------------------------
WITH yearly_sales AS (
    SELECT
        YEAR(order_date)     AS sales_year,
        ROUND(SUM(sales), 2) AS yearly_sales
    FROM orders
    GROUP BY YEAR(order_date)
)
SELECT
    sales_year,
    yearly_sales,
    LAG(yearly_sales) OVER (ORDER BY sales_year) AS prev_year_sales,
    ROUND(
        (yearly_sales - LAG(yearly_sales) OVER (ORDER BY sales_year)) /
        LAG(yearly_sales) OVER (ORDER BY sales_year) * 100, 2
    ) AS growth_pct
FROM yearly_sales
ORDER BY sales_year;

-- SQLite note: use strftime('%Y', order_date) instead of YEAR()

-- Expected output : 2014, 2015 (dip), 2016 (+29.5%), 2017 (+20.4%)

-- ----------------------------------------------------------------------------
-- E4. TOP CUSTOMER PER REGION (window function with PARTITION)
-- ----------------------------------------------------------------------------
-- Business Use : Identify the most valuable customer in every region for
--                region-specific account management.
-- ----------------------------------------------------------------------------
WITH customer_region AS (
    SELECT
        region,
        customer_name,
        ROUND(SUM(sales), 2) AS total_spend,
        ROW_NUMBER() OVER (PARTITION BY region
                           ORDER BY SUM(sales) DESC) AS region_rank
    FROM orders
    GROUP BY region, customer_name
)
SELECT
    region,
    customer_name,
    total_spend
FROM customer_region
WHERE region_rank = 1
ORDER BY total_spend DESC;

-- Expected output : 1 top customer for each of the 4 regions