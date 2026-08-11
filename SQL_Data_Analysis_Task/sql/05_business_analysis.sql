-- ============================================================================
--  PROJECT : Superstore Sales Data Analysis
--  FILE    : 05_business_analysis.sql
--  PURPOSE : Business insights - top/bottom products, profitability,
--            regional & segment performance, sales trends, discount impact
--  DATABASE: MySQL / SQLite
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. TOP 10 PRODUCTS BY SALES
-- ----------------------------------------------------------------------------
-- Business Use : These are the revenue generators. Protecting stock levels
--                and marketing spend here yields the biggest payoff.
-- ----------------------------------------------------------------------------
SELECT
    product_name,
    ROUND(SUM(sales), 2) AS total_sales
FROM orders
GROUP BY product_name
ORDER BY total_sales DESC
LIMIT 10;

-- Expected output : Canon imageCLASS 2200 tops the list (~$61,599)

-- ----------------------------------------------------------------------------
-- 2. TOP 10 PRODUCTS BY PROFIT
-- ----------------------------------------------------------------------------
-- Business Use : The true cash cows. Even if revenue is lower, these items
--                deliver the highest bottom-line contribution.
-- ----------------------------------------------------------------------------
SELECT
    product_name,
    ROUND(SUM(profit), 2) AS total_profit
FROM orders
GROUP BY product_name
ORDER BY total_profit DESC
LIMIT 10;

-- Expected output : Canon imageCLASS 2200 also leads profit (~$25,199)

-- ----------------------------------------------------------------------------
-- 3. BOTTOM 10 PRODUCTS BY PROFIT (LOSS MAKERS)
-- ----------------------------------------------------------------------------
-- Business Use : These products destroy value. Candidates for delisting,
--                price revision, or supply-chain renegotiation.
-- ----------------------------------------------------------------------------
SELECT
    product_name,
    ROUND(SUM(profit), 2) AS total_profit
FROM orders
GROUP BY product_name
ORDER BY total_profit ASC
LIMIT 10;

-- Expected output : Cubify Cube 3D Printer is the biggest loss (~ -$8,907)

-- ----------------------------------------------------------------------------
-- 4. MOST PROFITABLE CATEGORY
-- ----------------------------------------------------------------------------
-- Business Use : Confirms where the business should double-down.
-- ----------------------------------------------------------------------------
SELECT
    category,
    ROUND(SUM(profit), 2) AS total_profit
FROM orders
GROUP BY category
ORDER BY total_profit DESC
LIMIT 1;

-- Expected output : Technology (~$145,455)

-- ----------------------------------------------------------------------------
-- 5. LEAST PROFITABLE CATEGORY
-- ----------------------------------------------------------------------------
-- Business Use : The category bleeding money - needs a turnaround strategy.
-- ----------------------------------------------------------------------------
SELECT
    category,
    ROUND(SUM(profit), 2) AS total_profit
FROM orders
GROUP BY category
ORDER BY total_profit ASC
LIMIT 1;

-- Expected output : Furniture (~ -$17,814) - a NET LOSS

-- ----------------------------------------------------------------------------
-- 6. REGION WITH HIGHEST REVENUE
-- ----------------------------------------------------------------------------
-- Business Use : Where the bulk of revenue comes from - informs resource
--                allocation and regional hiring.
-- ----------------------------------------------------------------------------
SELECT
    region,
    ROUND(SUM(sales), 2) AS total_sales
FROM orders
GROUP BY region
ORDER BY total_sales DESC
LIMIT 1;

-- Expected output : West (~$725,458)

-- ----------------------------------------------------------------------------
-- 7. SEGMENT CONTRIBUTING MAXIMUM SALES
-- ----------------------------------------------------------------------------
-- Business Use : Highlights the customer group that drives the business.
-- ----------------------------------------------------------------------------
SELECT
    segment,
    ROUND(SUM(sales), 2)                             AS total_sales,
    ROUND(SUM(sales) * 100.0 /
          (SELECT SUM(sales) FROM orders), 2)        AS sales_share_pct
FROM orders
GROUP BY segment
ORDER BY total_sales DESC
LIMIT 1;

-- Expected output : Consumer (~$1,159,938, ~50.5% of sales)

-- ----------------------------------------------------------------------------
-- 8. MONTHLY SALES TREND
-- ----------------------------------------------------------------------------
-- Business Use : Track seasonality. We expect spikes around November/
--                December (holiday shopping season).
-- ----------------------------------------------------------------------------
SELECT
    DATE_FORMAT(order_date, '%Y-%m') AS sales_month,
    ROUND(SUM(sales), 2)             AS monthly_sales
FROM orders
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY sales_month;

-- SQLite note: use strftime('%Y-%m', order_date) instead of DATE_FORMAT

-- ----------------------------------------------------------------------------
-- 9. YEARLY SALES TREND
-- ----------------------------------------------------------------------------
-- Business Use : Year-over-year growth overview for executive reporting.
-- ----------------------------------------------------------------------------
SELECT
    YEAR(order_date)     AS sales_year,
    ROUND(SUM(sales), 2) AS yearly_sales,
    COUNT(*)             AS order_count
FROM orders
GROUP BY YEAR(order_date)
ORDER BY sales_year;

-- SQLite note: use strftime('%Y', order_date) instead of YEAR()

-- Expected output : 2014 ~$484k, 2015 ~$470k, 2016 ~$609k, 2017 ~$733k

-- ----------------------------------------------------------------------------
-- 10. AVERAGE ORDER VALUE (AOV)
-- ----------------------------------------------------------------------------
-- Business Use : AOV = total sales / total distinct orders.
--                AOV helps set marketing budgets and free-shipping thresholds.
-- ----------------------------------------------------------------------------
SELECT
    ROUND(SUM(sales) / COUNT(DISTINCT order_id), 2) AS avg_order_value
FROM orders;

-- Expected output : ~$392.00 per order

-- ----------------------------------------------------------------------------
-- 11. PROFIT MARGIN BY CATEGORY
-- ----------------------------------------------------------------------------
-- Business Use : Margin reveals efficiency - Technology is efficient,
--                Furniture makes a loss on every dollar of sales.
-- ----------------------------------------------------------------------------
SELECT
    category,
    ROUND(SUM(sales), 2)                         AS total_sales,
    ROUND(SUM(profit), 2)                        AS total_profit,
    ROUND(SUM(profit) / SUM(sales) * 100, 2)     AS profit_margin_pct
FROM orders
GROUP BY category
ORDER BY profit_margin_pct DESC;

-- Expected output : Technology ~17.4% > Office Supplies ~12.9% >
--                   Furniture ~ -2.5% (negative margin)

-- ----------------------------------------------------------------------------
-- 12. DISCOUNT IMPACT ON PROFIT
-- ----------------------------------------------------------------------------
-- Business Use : Prove that higher discounts erode profitability.
--                Grouping by discount bands shows the trend clearly.
-- ----------------------------------------------------------------------------
SELECT
    CASE
        WHEN discount = 0    THEN 'No Discount'
        WHEN discount <= 0.1 THEN '0-10%'
        WHEN discount <= 0.2 THEN '11-20%'
        WHEN discount <= 0.3 THEN '21-30%'
        ELSE                      '31%+'
    END                    AS discount_band,
    COUNT(*)               AS order_count,
    ROUND(SUM(sales), 2)   AS total_sales,
    ROUND(SUM(profit), 2)  AS total_profit,
    ROUND(SUM(profit) / SUM(sales) * 100, 2) AS profit_margin_pct
FROM orders
GROUP BY discount_band
ORDER BY MIN(discount);

-- Expected output : No-discount orders are most profitable;
--                   31%+ discount orders make a NET LOSS

-- ----------------------------------------------------------------------------
-- 13. LOSS-MAKING PRODUCTS (total profit < 0)
-- ----------------------------------------------------------------------------
-- Business Use : Every product that loses money overall. Basis for a
--                portfolio clean-up decision.
-- ----------------------------------------------------------------------------
SELECT
    product_name,
    ROUND(SUM(sales), 2)  AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM orders
GROUP BY product_name
HAVING SUM(profit) < 0
ORDER BY total_profit ASC;

-- Expected output : ~500+ loss-making products

-- ----------------------------------------------------------------------------
-- 14. ORDERS WITH HIGH DISCOUNTS (>= 30% discount)
-- ----------------------------------------------------------------------------
-- Business Use : High-discount orders usually carry negative profit.
--                Flagging them helps review discounting policy.
-- ----------------------------------------------------------------------------
SELECT
    order_id,
    order_date,
    product_name,
    discount,
    sales,
    profit
FROM orders
WHERE discount >= 0.30
ORDER BY discount DESC, profit ASC
LIMIT 20;

-- Expected output : 20 most heavily-discounted order lines

-- ----------------------------------------------------------------------------
-- 15. BONUS : TOP 5 CUSTOMERS BY TOTAL SPEND
-- ----------------------------------------------------------------------------
-- Business Use : Identify VIP customers for loyalty programs.
-- ----------------------------------------------------------------------------
SELECT
    customer_name,
    ROUND(SUM(sales), 2) AS total_spend,
    COUNT(DISTINCT order_id) AS total_orders
FROM orders
GROUP BY customer_name
ORDER BY total_spend DESC
LIMIT 5;

-- Expected output : Sean Miller tops the list (~$25,043 over 25+ orders)

-- ----------------------------------------------------------------------------
-- 16. BONUS : STATE-WISE PROFITABILITY
-- ----------------------------------------------------------------------------
-- Business Use : Geographic profitability - some states lose money due to
--                heavy discounts and shipping costs.
-- ----------------------------------------------------------------------------
SELECT
    state,
    ROUND(SUM(sales), 2)  AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM orders
GROUP BY state
ORDER BY total_profit ASC
LIMIT 10;

-- Expected output : Texas is the biggest loss-making state (~ -$22,000)