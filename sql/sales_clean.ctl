-- SQL*Loader control file for C:\SalesPerfprmanceDashboard\data\processed\sales_clean.csv
-- Run interactively as SALES_APP (prompts for password; no credentials stored):
--   sqlldr userid=SALES_APP@172.16.38.223:1521/FREEPDB1 control=C:\SalesPerfprmanceDashboard\sql\sales_clean.ctl log=C:\SalesPerfprmanceDashboard\sql\sales_clean_load.log bad=C:\SalesPerfprmanceDashboard\sql\sales_clean_load.bad discard=C:\SalesPerfprmanceDashboard\sql\sales_clean_load.dsc

OPTIONS (SKIP=1, ERRORS=0)
LOAD DATA
CHARACTERSET AL32UTF8
INFILE 'C:\SalesPerfprmanceDashboard\data\processed\sales_clean.csv' "STR X'0D0A'"
BADFILE 'C:\SalesPerfprmanceDashboard\sql\sales_clean_load.bad'
DISCARDFILE 'C:\SalesPerfprmanceDashboard\sql\sales_clean_load.dsc'
APPEND
INTO TABLE sales_clean
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
(
    row_id        CHAR(20),
    order_id      CHAR(30),
    order_date    DATE "YYYY-MM-DD",
    ship_date     DATE "YYYY-MM-DD",
    ship_mode     CHAR(50),
    customer_id   CHAR(30),
    customer_name CHAR(200),
    segment       CHAR(50),
    country       CHAR(100),
    city          CHAR(120),
    state         CHAR(120),
    postal_code   CHAR(20),
    region        CHAR(30),
    product_id    CHAR(50),
    category      CHAR(50),
    sub_category  CHAR(50),
    product_name  CHAR(500),
    sales         CHAR(30),
    quantity      CHAR(20),
    discount      CHAR(20),
    profit        CHAR(30)
)
