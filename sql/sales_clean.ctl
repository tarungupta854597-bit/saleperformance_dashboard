-- SQL*Loader control file for data/processed/sales_clean.csv (run from repository root)
-- Run interactively as SALES_APP (prompts for password; no credentials stored):
--   sqlldr userid=SALES_APP@SALES_PDB control=sql\sales_clean.ctl

OPTIONS (SKIP=1, ERRORS=0)
LOAD DATA
CHARACTERSET AL32UTF8
INFILE 'data\processed\sales_clean.csv' "STR X'0D0A'"
BADFILE 'sql\sales_clean_load.bad'
DISCARDFILE 'sql\sales_clean_load.dsc'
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
