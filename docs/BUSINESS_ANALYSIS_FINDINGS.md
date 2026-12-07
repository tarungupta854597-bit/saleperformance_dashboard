# Business Analysis Findings & SQL Quality Review

**Primary Source:** Oracle AI Database 26ai Free execution output ([03_business_analysis_results.txt](file:///C:/SalesPerfprmanceDashboard/sql/03_business_analysis_results.txt), generated from `SALES_APP.SALES_CLEAN` in `FREEPDB1`)
**Cross-Check Source:** [sales_clean.csv](file:///C:/SalesPerfprmanceDashboard/data/processed/sales_clean.csv) (`9,994` data rows)

---

## 1. Baseline Verification Summary

All baseline metrics in Oracle `SALES_CLEAN` match the cleaned CSV dataset:

| Metric | Oracle Output | CSV Cross-Check | Status |
|---|---:|---:|---|
| Total Line Items | `9,994` | `9,994` | Verified |
| Distinct Orders | `5,009` | `5,009` | Verified |
| Distinct Customers | `793` | `793` | Verified |
| Total Sales | `$2,297,200.86` | `$2,297,200.86` (`2297200.8603`) | Verified |
| Total Profit | `$286,397.02` | `$286,397.02` (`286397.0217`) | Verified |
| Total Quantity | `37,873` | `37,873` | Verified |
| Overall Profit Margin | `12.47%` | `12.47%` | Verified |
| Average Order Value | `$458.61` | `$458.61` | Verified |
| Negative-Profit Line Items | `1,871` | `1,871` | Verified |
| Monthly Groups (`TRUNC(order_date, 'MM')`) | `48` | `48` | Verified |

*(Note: All `1,871` legitimate negative-profit line items are preserved in `SALES_CLEAN` and included in every calculation. Note also that line-item counts represent order lines, whereas distinct order counts represent unique `ORDER_ID`s.)*

---

## 2. Detailed Findings by Analysis

### 2.1 Overall Business KPIs (Query 1)
- Across `2014-01-03` to `2017-12-30` (`Ship Date` through `2018-01-05`), the business generated **`$2,297,200.86`** in sales and **`$286,397.02`** in net profit (`12.47%` overall margin) across **`5,009`** orders (`9,994` line items, average `~2.0` line items per order).
- Nearly one in five line items (`1,871` of `9,994`, or `18.72%`) recorded negative profit.

### 2.2 Category Performance (Query 2)
| Category | Distinct Orders | Total Quantity | Total Sales | Total Profit | Profit Margin |
|---|---:|---:|---:|---:|---:|
| Technology | 1,544 | 6,939 | $836,154.03 | $145,454.95 | 17.40% |
| Furniture | 1,764 | 8,028 | $741,999.80 | $18,451.27 | 2.49% |
| Office Supplies | 3,742 | 22,906 | $719,047.03 | $122,490.80 | 17.04% |

- `Technology` leads both revenue (`36.4%` of total sales) and profit (`50.8%` of total profit).
- `Office Supplies` has the highest order frequency (`3,742` orders, `22,906` units) and strong margin (`17.04%`).
- `Furniture` generates `$741,999.80` in sales (`32.3%` of revenue) but only `$18,451.27` in profit (`2.49%` margin).
- *(Category order counts sum to `7,050 > 5,009` because a single multi-line order can contain items from multiple categories.)*

### 2.3 Regional Performance (Query 3)
| Region | Distinct Orders | Total Quantity | Total Sales | Total Profit | Profit Margin |
|---|---:|---:|---:|---:|---:|
| West | 1,611 | 12,266 | $725,457.82 | $108,418.45 | 14.94% |
| East | 1,401 | 10,618 | $678,781.24 | $91,522.78 | 13.48% |
| Central | 1,175 | 8,780 | $501,239.89 | $39,706.36 | 7.92% |
| South | 822 | 6,209 | $391,721.91 | $46,749.43 | 11.93% |

- `West` leads in orders, sales, profit, and margin (`14.94%`).
- `Central` records `$109,517.98` higher sales than `South`, yet lower net profit (`$39,706.36` vs `$46,749.43`) and the lowest regional margin (`7.92%`).
- Regional order counts sum cleanly to `5,009` because each order belongs to one region.

### 2.4 Monthly Sales & Profit Trends (Query 4)
- **Total monthly groups:** `48` continuous months from `2014-01-01` to `2017-12-01`.
- **Peak monthly sales:** `2017-11-01` (`$118,447.83`, `261` orders, `1,840` units, `$9,690.10` profit, `8.18%` margin).
- **Peak monthly profit:** `2016-12-01` (`$17,885.31` profit on `$96,999.04` sales, `18.44%` margin, `176` orders).
- **Second highest sales month:** `2016-12-01` (`$96,999.04`), followed by `2017-09-01` (`$87,866.65`, `$10,991.56` profit).
- **Negative-profit months (2 of 48):**
  - `2014-07-01`: `$33,946.39` sales, **`-$841.48` profit** (`-2.48%` margin, `65` orders)
  - `2015-01-01`: `$18,174.08` sales, **`-$3,281.01` profit** (`-18.05%` margin, `29` orders)
- Consistent Q4 (September–December) seasonal revenue peaks appear in every year (`2014`–`2017`), though high-revenue months do not always achieve the highest margin (`2017-11` had `8.18%` margin vs `27.21%` in `2016-10`).

### 2.5 Subcategory Performance (Query 5)
All `17` subcategories from Oracle output (ordered by `total_profit DESC`):
- **Top 5 profit contributors:** `Copiers` (`$55,617.82`, `37.20%` margin), `Phones` (`$44,515.73`, `13.49%`), `Accessories` (`$41,936.64`, `25.05%`), `Paper` (`$34,053.57`, `43.39%`), `Binders` (`$30,221.76`, `14.86%`).
- **Highest margin subcategories:** `Labels` (`44.42%`), `Paper` (`43.39%`), `Envelopes` (`42.27%`), `Copiers` (`37.20%`), `Fasteners` (`31.40%`).
- **Low-margin high-volume watch:** `Machines` generated `$189,238.63` in sales across `112` orders (`440` units) but netted only `$3,384.76` profit (`1.79%` margin).
- **Loss-making subcategories (3):** `Supplies` (`-$1,189.10`, `-2.55%`), `Bookcases` (`-$3,472.56`, `-3.02%`), and `Tables` (`-$17,725.48`, `-8.56%`).

### 2.6 Customer Segment Performance (Query 6)
| Segment | Distinct Orders | Distinct Customers | Total Sales | Total Profit | Margin % | Avg Order Value |
|---|---:|---:|---:|---:|---:|---:|
| Consumer | 2,586 | 409 | $1,161,401.35 | $134,119.21 | 11.55% | $449.11 |
| Corporate | 1,514 | 236 | $706,146.37 | $91,979.13 | 13.03% | $466.41 |
| Home Office | 909 | 148 | $429,653.15 | $60,298.68 | 14.03% | $472.67 |

- `Consumer` accounts for `50.56%` of total sales and `51.63%` of orders.
- `Home Office` has the smallest share (`18.70%` of sales) but the highest margin (`14.03%`) and highest Average Order Value (`$472.67`).

### 2.7 Discount-Band Analysis (Query 7)
| Discount Range | Line Items | Distinct Orders | Total Sales | Total Profit | Avg Profit / Item | Margin % | Neg-Profit Rows |
|---|---:|---:|---:|---:|---:|---:|---:|
| `1. No Discount (0%)` | 4,798 | 2,644 | $1,087,908.47 | $320,987.60 | $66.90 | 29.51% | 0 |
| `2. Low (0% - 20%]` | 3,803 | 2,507 | $846,522.24 | $100,785.47 | $26.50 | 11.91% | 523 |
| `3. Medium (20% - 40%]` | 460 | 400 | $234,137.90 | -$35,817.47 | -$77.86 | -15.30% | 415 |
| `4. High (> 40%)` | 933 | 737 | $128,632.25 | -$99,558.59 | -$106.71 | -77.40% | 933 |

- **Observed relationship:** Across these four bands, higher discount tiers are associated with lower profit margins and a sharply higher proportion of negative-profit line items (`0%` at `0%` discount, `13.75%` in `(0%–20%]`, `90.22%` in `(20%–40%]`, and `100.00%` in `>40%`).
- **Analytical boundary (Correlation vs. Causation):** This observational grouping shows an empirical association between higher discount levels and negative profit in historical records; it does **not** by itself prove that discounts alone caused the losses (product cost structures, regional pricing, shipping costs, or clearance discounting on already low-margin items could also contribute).

### 2.8 Top 10 Products by Sales (Query 8)
1. `TEC-CO-10004722` — `Canon imageCLASS 2200 Advanced Copier`: `$61,599.82` sales, `$25,199.93` profit (`40.91%`)
2. `OFF-BI-10003527` — `Fellowes PB500 Electric Punch Plastic Comb Binding Machine with Manual Bind`: `$27,453.38` sales, `$7,753.04` profit (`28.24%`)
3. `TEC-MA-10002412` — `Cisco TelePresence System EX90 Videoconferencing Unit`: `$22,638.48` sales, **`-$1,811.08` profit** (`-8.00%`)
4. `FUR-CH-10002024` — `HON 5400 Series Task Chairs for Big and Tall`: `$21,870.58` sales, **`$0.00` profit** (`0.00%`)
5. `OFF-BI-10001359` — `GBC DocuBind TL300 Electric Binding System`: `$19,823.48` sales, `$2,233.51` profit (`11.27%`)
6. `OFF-BI-10000545` — `GBC Ibimaster 500 Manual ProClick Binding System`: `$19,024.50` sales, `$760.98` profit (`4.00%`)
7. `TEC-CO-10001449` — `Hewlett Packard LaserJet 3310 Copier`: `$18,839.69` sales, `$6,983.88` profit (`37.07%`)
8. `TEC-MA-10001127` — `HP Designjet T520 Inkjet Large Format Printer - 24" Color`: `$18,374.90` sales, `$4,094.98` profit (`22.29%`)
9. `OFF-BI-10004995` — `GBC DocuBind P400 Electric Binding System`: `$17,965.07` sales, **`-$1,878.17` profit** (`-10.45%`)
10. `OFF-SU-10000151` — `High Speed Automatic Electric Letter Opener`: `$17,030.31` sales, **`-$262.00` profit** (`-1.54%`)

### 2.9 Negative-Profit Subcategories & Products (Queries 9A & 9B)
- **3 Negative-Profit Subcategories (`9A`):** `Tables` (`-$17,725.48`), `Bookcases` (`-$3,472.56`), and `Supplies` (`-$1,189.10`) total **`-$22,387.14`** net loss on `$368,519.07` sales.
- **304 Negative-Profit `(Product ID, Product Name)` Combinations (`9B`):** Worst 5 net losses are `Cubify CubeX 3D Printer Double Head Print` (`-$8,879.97`), `Lexmark MX611dhe Monochrome Laser Printer` (`-$4,589.97`), `Cubify CubeX 3D Printer Triple Head Print` (`-$3,839.99`), `Chromcraft Bull-Nose Wood Oval Conference Tables & Bases` (`-$2,876.12`), and `Bush Advantage Collection Racetrack Conference Table` (`-$1,934.40`).

---

## 3. Discrepancy Investigation: 306 (Earlier CSV Summary) vs. 304 (Oracle 9B)

### Verified Root Cause: IEEE-754 Binary Floating-Point Rounding vs. Exact Decimal Arithmetic
An exact row-by-row comparison between [03_business_analysis_results.txt](file:///C:/SalesPerfprmanceDashboard/sql/03_business_analysis_results.txt) (`304 rows selected`) and [sales_clean.csv](file:///C:/SalesPerfprmanceDashboard/data/processed/sales_clean.csv) revealed **exactly two products** included in the earlier Pandas `float64` summary (`306`) and excluded by Oracle (`304`):

1. **`FUR-CH-10004289` (`Global Super Steno Chair`, 7 rows):**
   - Individual CSV `Profit` values: `-87.3418`, `81.583`, `-23.0352`, `-5.7588`, `32.6332`, `-11.5176`, `13.4372`
   - Exact base-10 `Decimal` sum (and Oracle `NUMBER(12, 4)` sum): **`0.0000`** (`< 0` is `False`)
   - IEEE-754 `float64` sum in Python/Pandas: **`-4.440892098500626e-15`** (`< 0` evaluated to `True`)
2. **`OFF-SU-10003505` (`Premier Electric Letter Opener`, 8 rows):**
   - Individual CSV `Profit` values: `-34.758`, `28.965`, `34.758`, `17.379`, `11.586`, `-34.758`, `11.586`, `-34.758`
   - Exact base-10 `Decimal` sum (and Oracle `NUMBER(12, 4)` sum): **`0.000`** (`< 0` is `False`)
   - IEEE-754 `float64` sum in Python/Pandas: **`-3.552713678800501e-15`** (`< 0` evaluated to `True`)

- **Verification with Python `decimal.Decimal`:** Recomputing `(Product ID, Product Name)` sums in Python using exact `Decimal` arithmetic yields **`304`** negative-profit pairs — **matching Oracle's `304` count 100%**.
- **Conclusion:** Oracle `NUMBER(12, 4)` uses exact decimal arithmetic and is **correct** (`304`). The earlier `306` count was caused by floating-point epsilon dust (`~ -4e-15`) in Pandas `float64`.

---

## 4. Product ID / Product Name Identity Investigation

Cross-checking `PRODUCT_ID` and `PRODUCT_NAME` across all `9,994` rows in [sales_clean.csv](file:///C:/SalesPerfprmanceDashboard/data/processed/sales_clean.csv):
- Unique `PRODUCT_ID`s: **`1,862`**
- Unique `PRODUCT_NAME`s: **`1,850`**
- Unique `(PRODUCT_ID, PRODUCT_NAME)` pairs: **`1,894`**
- **`32` `PRODUCT_ID`s** map to multiple `PRODUCT_NAME`s in the source Superstore dataset (and **`16` `PRODUCT_NAME`s** appear under more than one `PRODUCT_ID`).
- **Impact on Query 9B:**
  - `TEC-MA-10001148` appears **twice** in Query 9B because that single ID is attached to two completely different products (`Swingline SM12-08 MicroCut Jam Free Shredder` at `-$447.99` and `Okidata MB491 Multifunction Printer` at `-$434.13`).
  - Five other `PRODUCT_ID`s (`FUR-BO-10002213`, `OFF-BI-10004632`, `TEC-AC-10002550`, `FUR-CH-10001146`, `TEC-PH-10002200`) have one profitable `PRODUCT_NAME` and one loss-making `PRODUCT_NAME`. Grouping by `PRODUCT_ID` alone returns `301` IDs (hiding those `5` loss-making products and merging `TEC-MA-10001148`'s two products into one).
  - Source records were intentionally **not** modified; grouping by `(PRODUCT_ID, PRODUCT_NAME)` accurately reflects the actual product line granularity in the dataset.

---

## 5. SQL Quality Review ([03_business_analysis.sql](file:///C:/SalesPerfprmanceDashboard/sql/03_business_analysis.sql))

Reviewed without modifying the script or `SALES_CLEAN`:

| Check | Result | Notes |
|---|---|---|
| Referenced columns exist in `SALES_CLEAN` | **Pass** | All 14 referenced columns match [01_create_sales_clean.sql](file:///C:/SalesPerfprmanceDashboard/sql/01_create_sales_clean.sql); all 10 queries executed with zero Oracle errors. |
| Aggregations & distinct order counts | **Pass** | Uses `COUNT(DISTINCT order_id)` and `COUNT(DISTINCT customer_id)` appropriately across all queries. |
| Monthly grouping | **Pass** | Uses `TRUNC(order_date, 'MM')` with `WHERE order_date IS NOT NULL`, yielding exact `48` chronological months. |
| Profit margin & zero-division safety | **Pass** | All margin and AOV ratios use `NULLIF(..., 0)` and `NVL(..., 0)`. |
| Top 10 ordering | **Pass** | Query 8 sorts by `total_sales DESC` before `FETCH FIRST 10 ROWS ONLY`. |
| Query 9B grouping consistency | **Pass** | Both Query 8 and Query 9B group by `(product_id, product_name)`, preserving distinct items when `PRODUCT_ID` is reused across `32` multi-name IDs. |

### Non-Blocking Display & Documentation Observations (No Script Rewrite Needed)
1. **SQL\*Plus column header truncation:** In Query 4 output, `ORDER_MONTH` printed as `ORDER_MONT` because the `DATE` column defaulted to 10 characters (`YYYY-MM-DD`). Adding `COLUMN order_month FORMAT A12` (or `HEADING 'ORDER_MONTH'`) is purely cosmetic.
2. **Spool character display (`¿`):** In Query 9B lines 198 & 200 (`FUR-CH-10003312` and `FUR-TA-10004256`), `01_data_cleaning.ipynb` originally read `SampleSuperstore.csv` with `encoding="latin1"`, turning Windows-1252 smart quotes (`0x93`/`0x94`) into Unicode `\x93`/`\x94` control characters, which SQL\*Plus spooled as `¿`. Power BI / UTF-8 tools preserve the data; no database change is needed.
3. **Decimal display formatting:** SQL\*Plus prints numeric values like `741999.8` or `.9` without trailing zeros unless formatted via `COLUMN ... FORMAT` or `TO_CHAR`. Underlying values in `SALES_CLEAN` are exact.
