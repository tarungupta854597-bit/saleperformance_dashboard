-- Phase 2: SQL Business Analysis for Sales Performance Dashboard
-- Target schema: SALES_APP.SALES_CLEAN in FREEPDB1
--
-- How to run from PowerShell (reusing project-local TNS_ADMIN, prompts securely for password):
--   $env:TNS_ADMIN = 'C:\SalesPerfprmanceDashboard\sql'
--   sqlplus SALES_APP@SALES_PDB @C:\SalesPerfprmanceDashboard\sql\03_business_analysis.sql
--
-- Note: Output is automatically saved to C:\SalesPerfprmanceDashboard\sql\03_business_analysis_results.txt

SET PAGESIZE 200
SET LINESIZE 220
SET TRIMSPOOL ON
SET FEEDBACK ON
ALTER SESSION SET NLS_DATE_FORMAT = 'YYYY-MM-DD';

SPOOL C:\SalesPerfprmanceDashboard\sql\03_business_analysis_results.txt

COLUMN category         FORMAT A18
COLUMN sub_category     FORMAT A16
COLUMN region           FORMAT A10
COLUMN segment          FORMAT A14
COLUMN discount_range   FORMAT A24
COLUMN product_id       FORMAT A18
COLUMN product_name     FORMAT A65

PROMPT =========================================================================
PROMPT 1. OVERALL BUSINESS KPIs
PROMPT =========================================================================
SELECT COUNT(*)                                                              AS total_line_items,
       COUNT(DISTINCT order_id)                                              AS distinct_orders,
       COUNT(DISTINCT customer_id)                                           AS distinct_customers,
       ROUND(SUM(NVL(sales, 0)), 2)                                          AS total_sales,
       ROUND(SUM(NVL(profit, 0)), 2)                                         AS total_profit,
       SUM(NVL(quantity, 0))                                                 AS total_quantity,
       ROUND((SUM(NVL(profit, 0)) / NULLIF(SUM(NVL(sales, 0)), 0)) * 100, 2) AS profit_margin_pct,
       ROUND(SUM(NVL(sales, 0)) / NULLIF(COUNT(DISTINCT order_id), 0), 2)    AS avg_order_value,
       COUNT(CASE WHEN profit < 0 THEN 1 END)                                AS negative_profit_rows
FROM sales_clean;

PROMPT =========================================================================
PROMPT 2. SALES, PROFIT, QUANTITY, AND PROFIT MARGIN BY CATEGORY
PROMPT =========================================================================
SELECT NVL(category, 'Unknown')                                              AS category,
       COUNT(DISTINCT order_id)                                              AS distinct_orders,
       SUM(NVL(quantity, 0))                                                 AS total_quantity,
       ROUND(SUM(NVL(sales, 0)), 2)                                          AS total_sales,
       ROUND(SUM(NVL(profit, 0)), 2)                                         AS total_profit,
       ROUND((SUM(NVL(profit, 0)) / NULLIF(SUM(NVL(sales, 0)), 0)) * 100, 2) AS profit_margin_pct
FROM sales_clean
GROUP BY NVL(category, 'Unknown')
ORDER BY total_sales DESC;

PROMPT =========================================================================
PROMPT 3. SALES AND PROFIT BY REGION
PROMPT =========================================================================
SELECT NVL(region, 'Unknown')                                                AS region,
       COUNT(DISTINCT order_id)                                              AS distinct_orders,
       SUM(NVL(quantity, 0))                                                 AS total_quantity,
       ROUND(SUM(NVL(sales, 0)), 2)                                          AS total_sales,
       ROUND(SUM(NVL(profit, 0)), 2)                                         AS total_profit,
       ROUND((SUM(NVL(profit, 0)) / NULLIF(SUM(NVL(sales, 0)), 0)) * 100, 2) AS profit_margin_pct
FROM sales_clean
GROUP BY NVL(region, 'Unknown')
ORDER BY total_sales DESC;

PROMPT =========================================================================
PROMPT 4. MONTHLY SALES AND PROFIT TRENDS
PROMPT =========================================================================
SELECT TRUNC(order_date, 'MM')                                               AS order_month,
       COUNT(DISTINCT order_id)                                              AS distinct_orders,
       SUM(NVL(quantity, 0))                                                 AS total_quantity,
       ROUND(SUM(NVL(sales, 0)), 2)                                          AS total_sales,
       ROUND(SUM(NVL(profit, 0)), 2)                                         AS total_profit,
       ROUND((SUM(NVL(profit, 0)) / NULLIF(SUM(NVL(sales, 0)), 0)) * 100, 2) AS profit_margin_pct
FROM sales_clean
WHERE order_date IS NOT NULL
GROUP BY TRUNC(order_date, 'MM')
ORDER BY order_month ASC;

PROMPT =========================================================================
PROMPT 5. SALES AND PROFIT BY PRODUCT SUBCATEGORY
PROMPT =========================================================================
SELECT NVL(category, 'Unknown')                                              AS category,
       NVL(sub_category, 'Unknown')                                          AS sub_category,
       COUNT(DISTINCT order_id)                                              AS distinct_orders,
       SUM(NVL(quantity, 0))                                                 AS total_quantity,
       ROUND(SUM(NVL(sales, 0)), 2)                                          AS total_sales,
       ROUND(SUM(NVL(profit, 0)), 2)                                         AS total_profit,
       ROUND((SUM(NVL(profit, 0)) / NULLIF(SUM(NVL(sales, 0)), 0)) * 100, 2) AS profit_margin_pct
FROM sales_clean
GROUP BY NVL(category, 'Unknown'),
         NVL(sub_category, 'Unknown')
ORDER BY total_profit DESC;

PROMPT =========================================================================
PROMPT 6. SALES, PROFIT, AND DISTINCT ORDERS BY CUSTOMER SEGMENT
PROMPT =========================================================================
SELECT NVL(segment, 'Unknown')                                               AS segment,
       COUNT(DISTINCT order_id)                                              AS distinct_orders,
       COUNT(DISTINCT customer_id)                                           AS distinct_customers,
       ROUND(SUM(NVL(sales, 0)), 2)                                          AS total_sales,
       ROUND(SUM(NVL(profit, 0)), 2)                                         AS total_profit,
       ROUND((SUM(NVL(profit, 0)) / NULLIF(SUM(NVL(sales, 0)), 0)) * 100, 2) AS profit_margin_pct,
       ROUND(SUM(NVL(sales, 0)) / NULLIF(COUNT(DISTINCT order_id), 0), 2)    AS avg_order_value
FROM sales_clean
GROUP BY NVL(segment, 'Unknown')
ORDER BY total_sales DESC;

PROMPT =========================================================================
PROMPT 7. DISCOUNT RANGES AND OBSERVED RELATIONSHIP WITH PROFIT
PROMPT (Reports observed profit metrics per discount band; does not imply causation)
PROMPT =========================================================================
WITH discount_bands AS (
    SELECT CASE
               WHEN discount IS NULL              THEN '0. Unknown'
               WHEN discount = 0                  THEN '1. No Discount (0%)'
               WHEN discount > 0 AND discount <= 0.20 THEN '2. Low (0% - 20%]'
               WHEN discount > 0.20 AND discount <= 0.40 THEN '3. Medium (20% - 40%]'
               ELSE '4. High (> 40%)'
           END AS discount_range,
           order_id,
           sales,
           profit
    FROM sales_clean
)
SELECT discount_range,
       COUNT(*)                                                              AS line_items,
       COUNT(DISTINCT order_id)                                              AS distinct_orders,
       ROUND(SUM(NVL(sales, 0)), 2)                                          AS total_sales,
       ROUND(SUM(NVL(profit, 0)), 2)                                         AS total_profit,
       ROUND(AVG(NVL(profit, 0)), 2)                                         AS avg_profit_per_item,
       ROUND((SUM(NVL(profit, 0)) / NULLIF(SUM(NVL(sales, 0)), 0)) * 100, 2) AS profit_margin_pct,
       COUNT(CASE WHEN profit < 0 THEN 1 END)                                AS negative_profit_rows
FROM discount_bands
GROUP BY discount_range
ORDER BY discount_range ASC;

PROMPT =========================================================================
PROMPT 8. TOP 10 PRODUCTS BY SALES
PROMPT =========================================================================
SELECT product_id,
       product_name,
       COUNT(DISTINCT order_id)                                              AS distinct_orders,
       SUM(NVL(quantity, 0))                                                 AS total_quantity,
       ROUND(SUM(NVL(sales, 0)), 2)                                          AS total_sales,
       ROUND(SUM(NVL(profit, 0)), 2)                                         AS total_profit,
       ROUND((SUM(NVL(profit, 0)) / NULLIF(SUM(NVL(sales, 0)), 0)) * 100, 2) AS profit_margin_pct
FROM sales_clean
GROUP BY product_id,
         product_name
ORDER BY total_sales DESC
FETCH FIRST 10 ROWS ONLY;

PROMPT =========================================================================
PROMPT 9A. SUBCATEGORIES WITH NEGATIVE TOTAL PROFIT
PROMPT =========================================================================
SELECT NVL(category, 'Unknown')                                              AS category,
       NVL(sub_category, 'Unknown')                                          AS sub_category,
       COUNT(DISTINCT order_id)                                              AS distinct_orders,
       SUM(NVL(quantity, 0))                                                 AS total_quantity,
       ROUND(SUM(NVL(sales, 0)), 2)                                          AS total_sales,
       ROUND(SUM(NVL(profit, 0)), 2)                                         AS total_profit,
       ROUND((SUM(NVL(profit, 0)) / NULLIF(SUM(NVL(sales, 0)), 0)) * 100, 2) AS profit_margin_pct
FROM sales_clean
GROUP BY NVL(category, 'Unknown'),
         NVL(sub_category, 'Unknown')
HAVING SUM(NVL(profit, 0)) < 0
ORDER BY total_profit ASC;

PROMPT =========================================================================
PROMPT 9B. PRODUCTS WITH NEGATIVE TOTAL PROFIT
PROMPT =========================================================================
SELECT product_id,
       product_name,
       COUNT(DISTINCT order_id)                                              AS distinct_orders,
       SUM(NVL(quantity, 0))                                                 AS total_quantity,
       ROUND(SUM(NVL(sales, 0)), 2)                                          AS total_sales,
       ROUND(SUM(NVL(profit, 0)), 2)                                         AS total_profit,
       ROUND((SUM(NVL(profit, 0)) / NULLIF(SUM(NVL(sales, 0)), 0)) * 100, 2) AS profit_margin_pct
FROM sales_clean
GROUP BY product_id,
         product_name
HAVING SUM(NVL(profit, 0)) < 0
ORDER BY total_profit ASC;

SPOOL OFF
EXIT;
