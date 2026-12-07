# Sales Performance Dashboard (Python + Oracle AI Database 26ai + Power BI)

An end-to-end retail sales analytics project built for a B.Tech CSE curriculum. Raw Superstore order data is cleaned and validated in Python (Pandas), stored and queried in **Oracle AI Database 26ai Free (`FREEPDB1`)**, and prepared for interactive executive visualization in **Power BI Desktop**.

---

## 1. Tools & Technologies

- **Data Cleaning & Exploratory Validation:** Python 3.13.9, Pandas 3.1.1, Jupyter Notebook
- **Relational Database & SQL Analytics:** Oracle AI Database 26ai Free (`23.26.4.0.0`), Pluggable Database `FREEPDB1`, SQL\*Plus, SQL\*Loader
- **Business Intelligence (Next Phase):** Microsoft Power BI Desktop (`2.160.1151.0`)

---

## 2. Dataset Description

- **Source:** [SampleSuperstore.csv](file:///C:/SalesPerfprmanceDashboard/data/raw/SampleSuperstore.csv) (`2,287,806` bytes)
- **Cleaned Dataset:** [sales_clean.csv](file:///C:/SalesPerfprmanceDashboard/data/processed/sales_clean.csv) (`2,316,995` bytes, UTF-8, CRLF)
- **Grain & Volume:** `9,994` order line items across `5,009` distinct orders, `793` customers, `21` columns, spanning `2014-01-03` to `2017-12-30` (`Ship Date` through `2018-01-05`).
- **Data Integrity Notes:**
  - `0` missing/null values across all 21 columns.
  - All `1,871` negative-profit records are intentionally preserved as genuine business losses.
  - `32` `PRODUCT_ID` values map to multiple `PRODUCT_NAME` values in the source dataset, so product-level SQL analyses group by `(PRODUCT_ID, PRODUCT_NAME)` (`1,894` combinations).

---

## 3. Project Structure

```text
C:\SalesPerfprmanceDashboard\
├── data\
│   ├── raw\SampleSuperstore.csv
│   └── processed\sales_clean.csv
├── docs\
│   ├── SQL_BUSINESS_ANALYSIS_GUIDE.md       # Beginner-friendly Hinglish SQL guide (all 10 queries)
│   ├── BUSINESS_ANALYSIS_FINDINGS.md        # Verified findings, 304 vs 306 audit, SQL quality review
│   └── POWER_BI_IMPLEMENTATION_GUIDE.md     # Step-by-step Power BI & DAX dashboard blueprint
├── notebooks\
│   └── 01_data_cleaning.ipynb               # Data cleaning, validation checks, baseline KPIs
├── powerbi\                                 # Target folder for SalesPerformanceDashboard.pbix
├── sql\
│   ├── tnsnames.ora                         # Project-local TNS alias (SALES_PDB -> FREEPDB1)
│   ├── 01_create_sales_clean.sql            # DDL for SALES_APP.SALES_CLEAN
│   ├── sales_clean.ctl                      # SQL*Loader control file (AL32UTF8, CRLF, RFC-4180 CSV)
│   ├── 02_validate_sales_clean.sql          # Post-import validation queries
│   ├── 03_business_analysis.sql             # 10 business analysis SQL queries (1–8, 9A, 9B)
│   └── 03_business_analysis_results.txt     # Verified Oracle execution spool output
└── README.md
```

---

## 4. Data Cleaning & Oracle Import Summary

1. **Cleaning ([01_data_cleaning.ipynb](file:///C:/SalesPerfprmanceDashboard/notebooks/01_data_cleaning.ipynb)):** Standardized headers, parsed `Order Date` and `Ship Date` into ISO `YYYY-MM-DD`, validated numeric columns (`Sales`, `Quantity`, `Discount`, `Profit`), verified `Order Date <= Ship Date` and `Sales >= 0`, preserved all `1,871` negative-profit records, and exported [sales_clean.csv](file:///C:/SalesPerfprmanceDashboard/data/processed/sales_clean.csv).
2. **Database Setup ([01_create_sales_clean.sql](file:///C:/SalesPerfprmanceDashboard/sql/01_create_sales_clean.sql)):** Created `SALES_CLEAN` under `SALES_APP` in `FREEPDB1` (`AL32UTF8` character set) with primary key `ROW_ID` and integrity check constraints (without blocking negative `PROFIT`).
3. **Import & Validation ([sales_clean.ctl](file:///C:/SalesPerfprmanceDashboard/sql/sales_clean.ctl), [02_validate_sales_clean.sql](file:///C:/SalesPerfprmanceDashboard/sql/02_validate_sales_clean.sql)):** Loaded all `9,994` rows via SQL\*Loader using project-local [tnsnames.ora](file:///C:/SalesPerfprmanceDashboard/sql/tnsnames.ora) (`SALES_PDB`) and verified exact row counts, totals, date bounds, and UTF-8 / quoted product names.

---

## 5. SQL Analyses Performed ([03_business_analysis.sql](file:///C:/SalesPerfprmanceDashboard/sql/03_business_analysis.sql))

1. **Overall Business KPIs** (`9,994` rows, `5,009` orders, `793` customers, `$2,297,200.86` sales, `$286,397.02` profit)
2. **Category Performance** (`Technology`, `Furniture`, `Office Supplies`)
3. **Regional Performance** (`West`, `East`, `Central`, `South`)
4. **Monthly Sales & Profit Trends** (`48` months via `TRUNC(order_date, 'MM')`)
5. **Product Subcategory Performance** (`17` subcategories)
6. **Customer Segment Performance** (`Consumer`, `Corporate`, `Home Office`)
7. **Discount-Band Profitability** (`0%`, `(0%–20%]`, `(20%–40%]`, `>40%`)
8. **Top 10 Products by Sales** (`FETCH FIRST 10 ROWS ONLY`)
9. **Negative-Profit Subcategories (`9A`) & Products (`9B`)** (`3` subcategories, `304` `(product_id, product_name)` pairs)

---

## 6. Key Findings

- **Overall:** `$2,297,200.86` total sales, `$286,397.02` total profit (`12.47%` margin), `37,873` units sold, `$458.61` Average Order Value.
- **Categories:** `Technology` leads profit (`$145,454.95`, `17.40%`), `Office Supplies` follows (`$122,490.80`, `17.04%`), while `Furniture` generates `$741,999.80` in sales at only `2.49%` margin (`$18,451.27`).
- **Regions:** `West` (`$108,418.45`, `14.94%`) and `East` (`$91,522.78`, `13.48%`) outperform `Central` (`$39,706.36`, `7.92%`) and `South` (`$46,749.43`, `11.93%`).
- **Seasonality:** Strong Q4 peaks every year; highest sales month is `2017-11` (`$118,447.83`), highest profit month is `2016-12` (`$17,885.31`), with two negative-profit months (`2014-07` at `-$841.48` and `2015-01` at `-$3,281.01`).
- **Discount Relationship (Observed):** Higher discount bands show progressively lower margins (`29.51%` at `0%` discount down to `-77.40%` above `40%`, where all `933` line items have negative profit). This is an observed association, not proof of single-factor causation.
- **Loss Drivers:** `Tables` (`-$17,725.48`), `Bookcases` (`-$3,472.56`), and `Supplies` (`-$1,189.10`) are the three net-negative subcategories; `304` `(product_id, product_name)` combinations have negative net profit in exact Oracle decimal arithmetic.

---

## 7. How to Run the SQL Analysis

From PowerShell (using your `SALES_APP` password enclosed in double quotes `"..."` at the prompt if it contains `@`):

```powershell
$env:TNS_ADMIN = 'C:\SalesPerfprmanceDashboard\sql'
sqlplus SALES_APP@SALES_PDB @C:\SalesPerfprmanceDashboard\sql\03_business_analysis.sql
```

Results are spooled automatically to [03_business_analysis_results.txt](file:///C:/SalesPerfprmanceDashboard/sql/03_business_analysis_results.txt).

---

## 8. Project Status & Remaining Work

- [x] **Phase 1:** Python data cleaning & CSV validation ([01_data_cleaning.ipynb](file:///C:/SalesPerfprmanceDashboard/notebooks/01_data_cleaning.ipynb))
- [x] **Phase 1B:** Oracle schema creation, SQL\*Loader import (`9,994` rows), and baseline verification
- [x] **Phase 2:** SQL business analysis & verification ([03_business_analysis.sql](file:///C:/SalesPerfprmanceDashboard/sql/03_business_analysis.sql), [03_business_analysis_results.txt](file:///C:/SalesPerfprmanceDashboard/sql/03_business_analysis_results.txt))
- [x] **Phase 2B:** Hinglish SQL study guide, findings audit, and Power BI blueprint (`docs\`)
- [ ] **Phase 3 (Remaining):** Connect Power BI Desktop to `SALES_APP.SALES_CLEAN` (`172.16.38.223:1521/FREEPDB1`), build visuals and DAX measures per [POWER_BI_IMPLEMENTATION_GUIDE.md](file:///C:/SalesPerfprmanceDashboard/docs/POWER_BI_IMPLEMENTATION_GUIDE.md), validate KPIs against Oracle, and save `.pbix` under `powerbi\`
- [ ] **Phase 4 (Remaining):** Final college project presentation slides & viva preparation using [SQL_BUSINESS_ANALYSIS_GUIDE.md](file:///C:/SalesPerfprmanceDashboard/docs/SQL_BUSINESS_ANALYSIS_GUIDE.md)
