-- Create SALES_CLEAN table in FREEPDB1 as SALES_APP
-- Run with:
--   Configure sql/tnsnames.ora locally, then run:
--   sqlplus SALES_APP@SALES_PDB @sql/01_create_sales_clean.sql

WHENEVER SQLERROR EXIT SQL.SQLCODE

SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS container_name,
       USER AS current_user
FROM DUAL;

CREATE TABLE sales_clean (
    row_id        NUMBER(10)          NOT NULL,
    order_id      VARCHAR2(20)        NOT NULL,
    order_date    DATE                NOT NULL,
    ship_date     DATE                NOT NULL,
    ship_mode     VARCHAR2(30)        NOT NULL,
    customer_id   VARCHAR2(20)        NOT NULL,
    customer_name VARCHAR2(100 CHAR)  NOT NULL,
    segment       VARCHAR2(30)        NOT NULL,
    country       VARCHAR2(50 CHAR)   NOT NULL,
    city          VARCHAR2(60 CHAR)   NOT NULL,
    state         VARCHAR2(60 CHAR)   NOT NULL,
    postal_code   VARCHAR2(10)        NOT NULL,
    region        VARCHAR2(20)        NOT NULL,
    product_id    VARCHAR2(30)        NOT NULL,
    category      VARCHAR2(30)        NOT NULL,
    sub_category  VARCHAR2(30)        NOT NULL,
    product_name  VARCHAR2(255 CHAR)  NOT NULL,
    sales         NUMBER(12, 4)       NOT NULL,
    quantity      NUMBER(6)           NOT NULL,
    discount      NUMBER(5, 4)        NOT NULL,
    profit        NUMBER(12, 4)       NOT NULL,
    CONSTRAINT pk_sales_clean PRIMARY KEY (row_id),
    CONSTRAINT chk_sales_clean_dates CHECK (order_date <= ship_date),
    CONSTRAINT chk_sales_clean_sales CHECK (sales >= 0),
    CONSTRAINT chk_sales_clean_qty   CHECK (quantity > 0),
    CONSTRAINT chk_sales_clean_disc  CHECK (discount >= 0 AND discount <= 1)
);

SELECT table_name, tablespace_name
FROM user_tables
WHERE table_name = 'SALES_CLEAN';

EXIT;
