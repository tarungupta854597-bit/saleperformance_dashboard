-- Post-import validation queries for SALES_CLEAN
-- Run with:
--   sqlplus SALES_APP@172.16.38.223:1521/FREEPDB1 @C:\SalesPerfprmanceDashboard\sql\02_validate_sales_clean.sql

SET PAGESIZE 100 LINESIZE 200 FEEDBACK ON
ALTER SESSION SET NLS_DATE_FORMAT = 'YYYY-MM-DD';

PROMPT === 1. Container, User, Row Count, and Key Bounds ===
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS container_name,
       USER AS current_user,
       COUNT(*) AS total_rows,
       COUNT(DISTINCT order_id) AS distinct_order_ids,
       MIN(row_id) AS min_row_id,
       MAX(row_id) AS max_row_id
FROM sales_clean;

PROMPT === 2. Date Ranges and Order <= Ship Check ===
SELECT MIN(order_date) AS min_order_date,
       MAX(order_date) AS max_order_date,
       MIN(ship_date) AS min_ship_date,
       MAX(ship_date) AS max_ship_date,
       COUNT(CASE WHEN order_date > ship_date THEN 1 END) AS invalid_date_order_rows
FROM sales_clean;

PROMPT === 3. Measure Totals and Negative Profit Preservation ===
SELECT TO_CHAR(SUM(sales), 'FM9999999990.0000') AS total_sales,
       SUM(quantity) AS total_quantity,
       TO_CHAR(SUM(profit), 'FM9999999990.0000') AS total_profit,
       COUNT(CASE WHEN profit < 0 THEN 1 END) AS negative_profit_rows,
       TO_CHAR(MIN(profit), 'FM9999999990.0000') AS min_profit,
       TO_CHAR(MAX(profit), 'FM9999999990.0000') AS max_profit
FROM sales_clean;

PROMPT === 4. Special Characters and CSV Escaping Checks ===
SELECT COUNT(CASE WHEN product_name LIKE '%"%' THEN 1 END) AS product_names_with_double_quote,
       COUNT(CASE WHEN product_name LIKE '%,%' THEN 1 END) AS product_names_with_comma,
       COUNT(CASE WHEN LENGTH(postal_code) IN (4, 5) THEN 1 END) AS valid_postal_code_lengths
FROM sales_clean;

COLUMN customer_name FORMAT A28
COLUMN product_name FORMAT A75
SELECT row_id, customer_name
FROM sales_clean
WHERE customer_name IN ('Roy Französisch', 'Resi Pölking', 'Peter Bühler')
ORDER BY row_id
FETCH FIRST 5 ROWS ONLY;

SELECT row_id, product_name
FROM sales_clean
WHERE row_id IN (2, 13, 21)
   OR product_name LIKE '%"%'
ORDER BY row_id
FETCH FIRST 5 ROWS ONLY;

EXIT;
