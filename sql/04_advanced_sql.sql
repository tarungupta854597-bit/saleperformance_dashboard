-- =========================================================================
-- Phase 2: Advanced Oracle SQL (JOINs, Window Functions, Reporting Views)
-- Target schema: SALES_APP.SALES_CLEAN in FREEPDB1 (9,994 rows)
--
-- Prerequisites before running:
--   1. Ensure Windows service OracleOraDB23Home1TNSListener is running.
--   2. Run as SALES_APP (requires CREATE VIEW privilege or DBA grant;
--      note: SALES_APP currently has CREATE SESSION and CREATE TABLE.
--      If ORA-01031 occurs on CREATE VIEW, grant CREATE VIEW to SALES_APP
--      inside FREEPDB1 as SYSDBA first:
--        ALTER SESSION SET CONTAINER = FREEPDB1;
--        GRANT CREATE VIEW TO SALES_APP;
--   )
--
-- How to execute from PowerShell (prompts securely for password):
--   $env:TNS_ADMIN = 'C:\SalesPerfprmanceDashboard\sql'
--   sqlplus SALES_APP@SALES_PDB @C:\SalesPerfprmanceDashboard\sql\04_advanced_sql.sql
-- =========================================================================

SET PAGESIZE 200
SET LINESIZE 220
SET TRIMSPOOL ON
SET FEEDBACK ON
SET DEFINE OFF
ALTER SESSION SET NLS_DATE_FORMAT = 'YYYY-MM-DD';

COLUMN category      FORMAT A18
COLUMN sub_category  FORMAT A16
COLUMN region        FORMAT A10
COLUMN product_id    FORMAT A18
COLUMN product_name  FORMAT A60

-- =========================================================================
-- 1. CTE-BASED SQL JOIN EXAMPLE
-- Purpose:
--   Build two separate CTE summaries from SALES_CLEAN—(a) product sales
--   and profitability summary, and (b) product order and discount summary—
--   and join them using PRODUCT_ID (and PRODUCT_NAME, because 32 PRODUCT_ID
--   values appear with multiple PRODUCT_NAME strings in the dataset).
-- Expected Output:
--   Top 15 products by total sales combining revenue, profit, order count,
--   and average discount without creating extra physical tables.
-- Business Relevance:
--   Combines financial performance with order/discount behavior in one view
--   to spot high-revenue products that suffer weak margins or heavy discounts.
-- =========================================================================
PROMPT === 1. CTE JOIN: Product Sales Summary + Product Order/Discount Summary ===
WITH product_sales_summary AS (
    SELECT product_id,
           product_name,
           SUM(NVL(quantity, 0))                                                 AS total_quantity,
           ROUND(SUM(NVL(sales, 0)), 2)                                          AS total_sales,
           ROUND(SUM(NVL(profit, 0)), 2)                                         AS total_profit,
           ROUND((SUM(NVL(profit, 0)) / NULLIF(SUM(NVL(sales, 0)), 0)) * 100, 2) AS profit_margin_pct
    FROM sales_clean
    GROUP BY product_id,
             product_name
),
product_order_summary AS (
    SELECT product_id,
           product_name,
           COUNT(*)                               AS line_items,
           COUNT(DISTINCT order_id)               AS distinct_orders,
           ROUND(AVG(NVL(discount, 0)) * 100, 2)  AS avg_discount_pct
    FROM sales_clean
    GROUP BY product_id,
             product_name
)
SELECT s.product_id,
       s.product_name,
       o.distinct_orders,
       o.line_items,
       s.total_quantity,
       s.total_sales,
       s.total_profit,
       s.profit_margin_pct,
       o.avg_discount_pct
FROM product_sales_summary s
INNER JOIN product_order_summary o
        ON s.product_id = o.product_id
       AND s.product_name = o.product_name
ORDER BY s.total_sales DESC
FETCH FIRST 15 ROWS ONLY;

-- =========================================================================
-- 2. WINDOW FUNCTION EXAMPLES
-- =========================================================================

-- -------------------------------------------------------------------------
-- 2A. RANK() and DENSE_RANK(): Rank Top 10 Products by Total Sales
-- Purpose:
--   Assigns both RANK() (skips numbers on ties) and DENSE_RANK() (no gaps
--   on ties) across all products ordered by total sales descending.
-- Expected Output:
--   10 rows showing exact rank alongside sales, profit, and profit margin.
-- Business Relevance:
--   Identifies flagship revenue products cleanly while handling ties fairly.
-- -------------------------------------------------------------------------
PROMPT === 2A. RANK() and DENSE_RANK(): Top 10 Products by Total Sales ===
WITH product_totals AS (
    SELECT product_id,
           product_name,
           COUNT(DISTINCT order_id)                                              AS distinct_orders,
           ROUND(SUM(NVL(sales, 0)), 2)                                          AS total_sales,
           ROUND(SUM(NVL(profit, 0)), 2)                                         AS total_profit,
           ROUND((SUM(NVL(profit, 0)) / NULLIF(SUM(NVL(sales, 0)), 0)) * 100, 2) AS profit_margin_pct
    FROM sales_clean
    GROUP BY product_id,
             product_name
)
SELECT RANK() OVER (ORDER BY total_sales DESC)       AS sales_rank,
       DENSE_RANK() OVER (ORDER BY total_sales DESC) AS sales_dense_rank,
       product_id,
       product_name,
       distinct_orders,
       total_sales,
       total_profit,
       profit_margin_pct
FROM product_totals
ORDER BY total_sales DESC
FETCH FIRST 10 ROWS ONLY;

-- -------------------------------------------------------------------------
-- 2B. ROW_NUMBER(): Top 3 Products Within Each Category
-- Purpose:
--   Uses PARTITION BY category with ROW_NUMBER() to generate a strict 1..N
--   sequence per category, then filters to the top 3 products per category.
-- Expected Output:
--   9 rows total (3 top-selling products each for Technology, Furniture,
--   and Office Supplies).
-- Business Relevance:
--   Helps category managers compare best-sellers within each business line.
-- -------------------------------------------------------------------------
PROMPT === 2B. ROW_NUMBER(): Top 3 Products per Category ===
WITH category_product_sales AS (
    SELECT NVL(category, 'Unknown')                                              AS category,
           product_id,
           product_name,
           ROUND(SUM(NVL(sales, 0)), 2)                                          AS total_sales,
           ROUND(SUM(NVL(profit, 0)), 2)                                         AS total_profit,
           ROUND((SUM(NVL(profit, 0)) / NULLIF(SUM(NVL(sales, 0)), 0)) * 100, 2) AS profit_margin_pct
    FROM sales_clean
    GROUP BY NVL(category, 'Unknown'),
             product_id,
             product_name
),
ranked_by_category AS (
    SELECT category,
           ROW_NUMBER() OVER (
               PARTITION BY category
               ORDER BY total_sales DESC, product_id ASC
           ) AS category_rank,
           product_id,
           product_name,
           total_sales,
           total_profit,
           profit_margin_pct
    FROM category_product_sales
)
SELECT category,
       category_rank,
       product_id,
       product_name,
       total_sales,
       total_profit,
       profit_margin_pct
FROM ranked_by_category
WHERE category_rank <= 3
ORDER BY category ASC,
         category_rank ASC;

-- -------------------------------------------------------------------------
-- 2C. SUM() OVER(): Monthly Running Sales Total
-- Purpose:
--   Aggregates sales and profit by month using TRUNC(order_date, 'MM') and
--   computes a cumulative running sales total across all 48 months using
--   SUM() OVER (ORDER BY order_month ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW).
-- Expected Output:
--   48 chronological monthly rows ending at cumulative sales = 2,297,200.86.
-- Business Relevance:
--   Shows cumulative revenue growth trajectory over the 4-year period.
-- -------------------------------------------------------------------------
PROMPT === 2C. SUM() OVER(): Monthly Sales and Cumulative Running Total ===
WITH monthly_totals AS (
    SELECT TRUNC(order_date, 'MM')       AS order_month,
           COUNT(DISTINCT order_id)      AS distinct_orders,
           SUM(NVL(sales, 0))            AS raw_monthly_sales,
           SUM(NVL(profit, 0))           AS raw_monthly_profit
    FROM sales_clean
    WHERE order_date IS NOT NULL
    GROUP BY TRUNC(order_date, 'MM')
)
SELECT order_month,
       distinct_orders,
       ROUND(raw_monthly_sales, 2)  AS monthly_sales,
       ROUND(raw_monthly_profit, 2) AS monthly_profit,
       ROUND(
           SUM(raw_monthly_sales) OVER (
               ORDER BY order_month
               ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
           ),
           2
       ) AS running_total_sales
FROM monthly_totals
ORDER BY order_month ASC;

-- =========================================================================
-- 3. ORACLE REPORTING VIEWS
-- Note: Views simplify BI/dashboard queries without duplicating data.
-- =========================================================================

-- -------------------------------------------------------------------------
-- View 1: VW_MONTHLY_SALES
-- Purpose:
--   Reusable monthly KPI summary (orders, units, sales, profit, margin %).
-- Expected Output:
--   48 rows (one per calendar month from 2014-01-01 to 2017-12-01).
-- Business Relevance:
--   Supports Power BI or SQL trend reporting without repeating TRUNC logic.
-- -------------------------------------------------------------------------
PROMPT === Creating View: VW_MONTHLY_SALES ===
CREATE OR REPLACE VIEW vw_monthly_sales AS
SELECT TRUNC(order_date, 'MM')                                               AS order_month,
       COUNT(*)                                                              AS line_items,
       COUNT(DISTINCT order_id)                                              AS distinct_orders,
       SUM(NVL(quantity, 0))                                                 AS total_quantity,
       ROUND(SUM(NVL(sales, 0)), 2)                                          AS total_sales,
       ROUND(SUM(NVL(profit, 0)), 2)                                         AS total_profit,
       ROUND((SUM(NVL(profit, 0)) / NULLIF(SUM(NVL(sales, 0)), 0)) * 100, 2) AS profit_margin_pct
FROM sales_clean
WHERE order_date IS NOT NULL
GROUP BY TRUNC(order_date, 'MM');

-- -------------------------------------------------------------------------
-- View 2: VW_PRODUCT_PERFORMANCE
-- Purpose:
--   Product-level performance summary grouped by category, sub_category,
--   product_id, and product_name (1,894 unique product combinations).
-- Expected Output:
--   1,894 rows with sales, profit, margin %, average discount %, and order count.
-- Business Relevance:
--   Reusable source for Top-N product reports and negative-profit SKU audits.
-- -------------------------------------------------------------------------
PROMPT === Creating View: VW_PRODUCT_PERFORMANCE ===
CREATE OR REPLACE VIEW vw_product_performance AS
SELECT NVL(category, 'Unknown')                                              AS category,
       NVL(sub_category, 'Unknown')                                          AS sub_category,
       product_id,
       product_name,
       COUNT(*)                                                              AS line_items,
       COUNT(DISTINCT order_id)                                              AS distinct_orders,
       SUM(NVL(quantity, 0))                                                 AS total_quantity,
       ROUND(SUM(NVL(sales, 0)), 2)                                          AS total_sales,
       ROUND(SUM(NVL(profit, 0)), 2)                                         AS total_profit,
       ROUND((SUM(NVL(profit, 0)) / NULLIF(SUM(NVL(sales, 0)), 0)) * 100, 2) AS profit_margin_pct,
       ROUND(AVG(NVL(discount, 0)) * 100, 2)                                 AS avg_discount_pct
FROM sales_clean
GROUP BY NVL(category, 'Unknown'),
         NVL(sub_category, 'Unknown'),
         product_id,
         product_name;

-- -------------------------------------------------------------------------
-- View 3: VW_REGION_PERFORMANCE
-- Purpose:
--   Regional KPI summary using COUNT(DISTINCT order_id) and COUNT(DISTINCT
--   customer_id) so multi-item orders are never double-counted.
-- Expected Output:
--   4 rows (West, East, Central, South).
-- Business Relevance:
--   Enables quick regional sales, profit, margin, and AOV comparisons.
-- -------------------------------------------------------------------------
PROMPT === Creating View: VW_REGION_PERFORMANCE ===
CREATE OR REPLACE VIEW vw_region_performance AS
SELECT NVL(region, 'Unknown')                                                AS region,
       COUNT(*)                                                              AS line_items,
       COUNT(DISTINCT order_id)                                              AS distinct_orders,
       COUNT(DISTINCT customer_id)                                           AS distinct_customers,
       SUM(NVL(quantity, 0))                                                 AS total_quantity,
       ROUND(SUM(NVL(sales, 0)), 2)                                          AS total_sales,
       ROUND(SUM(NVL(profit, 0)), 2)                                         AS total_profit,
       ROUND((SUM(NVL(profit, 0)) / NULLIF(SUM(NVL(sales, 0)), 0)) * 100, 2) AS profit_margin_pct,
       ROUND(SUM(NVL(sales, 0)) / NULLIF(COUNT(DISTINCT order_id), 0), 2)    AS avg_order_value
FROM sales_clean
GROUP BY NVL(region, 'Unknown');

-- =========================================================================
-- 4. POST-CREATION VIEW VERIFICATION QUERIES
-- =========================================================================
PROMPT === Verifying Reporting Views ===
SELECT COUNT(*) AS monthly_view_rows FROM vw_monthly_sales;

SELECT COUNT(*) AS product_view_rows FROM vw_product_performance;

SELECT region, distinct_orders, total_sales, total_profit, profit_margin_pct, avg_order_value
FROM vw_region_performance
ORDER BY total_sales DESC;

EXIT;
