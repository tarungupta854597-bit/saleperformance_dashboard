# Sales Performance Dashboard

An end-to-end retail sales analytics project created for a B.Tech CSE curriculum. It cleans and validates sales data in Python, loads it into Oracle Database, performs SQL analysis, and presents the results in Power BI.

## What I built

- A repeatable Pandas cleaning and validation notebook.
- An Oracle schema and SQL*Loader import workflow.
- SQL analysis for KPIs, categories, regions, trends, discount bands, and loss-making products.
- A Power BI semantic model and report definition with measures and interactive visuals.
- Written business findings and a Hinglish SQL study guide.

## Dataset attribution

This project uses the **Sample Superstore / Superstore Sales** sample dataset. It is fictitious retail data published by Tableau for learning and demonstration. The unmodified input is stored as `data/raw/SampleSuperstore.csv`; `data/processed/sales_clean.csv` is this project's cleaned derivative.

- [Tableau Public sample data](https://public.tableau.com/app/resources/sample-data)
- [Tableau's description of the Sample - Superstore data source](https://help.tableau.com/current/guides/get-started-tutorial/en-us/get-started-tutorial-connect.htm)

The analysis results are educational examples, not real business performance data.

## Project structure

```text
.
|-- data/
|   |-- raw/SampleSuperstore.csv
|   `-- processed/sales_clean.csv
|-- docs/
|-- notebooks/01_data_cleaning.ipynb
|-- powerbi/
|-- sql/
|   |-- 01_create_sales_clean.sql
|   |-- 02_validate_sales_clean.sql
|   |-- 03_business_analysis.sql
|   `-- sales_clean.ctl
`-- README.md
```

## Key data checks

- 9,994 order-line records across 5,009 orders and 793 customers.
- Zero missing values across the 21 source columns.
- Negative-profit records are preserved because they represent valid loss-making transactions.
- Product reporting groups by both `PRODUCT_ID` and `PRODUCT_NAME` to handle reused identifiers in the source data.

## Run the analysis

1. Create an Oracle database and configure a local TNS alias. Copy `sql/tnsnames.ora.example` to `sql/tnsnames.ora`, then replace `YOUR_ORACLE_HOST` with your own host. `tnsnames.ora` is deliberately ignored by Git.
2. From the repository root, set the Oracle client configuration path and run the scripts:

```powershell
$env:TNS_ADMIN = "$PWD\sql"
sqlplus SALES_APP@SALES_PDB @sql\01_create_sales_clean.sql
sqlldr userid=SALES_APP@SALES_PDB control=sql\sales_clean.ctl
sqlplus SALES_APP@SALES_PDB @sql\02_validate_sales_clean.sql
sqlplus SALES_APP@SALES_PDB @sql\03_business_analysis.sql
```

`sql/03_business_analysis_results.txt` is generated locally when the final command runs.

## Power BI

The Power BI project files use a placeholder Oracle connection. Before refreshing the model, replace `YOUR_ORACLE_HOST` with your local Oracle host and provide your own credentials. No database credentials or private network addresses are included in this repository.

## Project status

- [x] Data cleaning and validation
- [x] Oracle schema, import, and SQL analysis
- [x] Power BI report definition
- [ ] Final presentation and viva preparation
