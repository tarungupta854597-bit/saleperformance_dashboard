# SQL Business Analysis Guide (Simple Hinglish)

Ye guide [03_business_analysis.sql](file:///C:/SalesPerfprmanceDashboard/sql/03_business_analysis.sql) ki **saari 10 queries (1–8, 9A, 9B)** ko step-by-step simple Hinglish (Roman script) mein samjhati hai. Har SQL keyword aur technical term English mein rakha gaya hai taaki college viva aur real-world SQL dono ke liye clear rahe.

---

## Part A: SQL Basics (Sabse Pehle Ye Concepts Clear Karo)

### 1. What is SQL?
**SQL (Structured Query Language)** ek standard language hai jisse hum relational database (jaise Oracle AI Database 26ai) se baat karte hain — data store karne, filter karne, group karne, aur business questions ke answers nikalne ke liye.

### 2. What is a `SELECT` query?
`SELECT` query database se data **read/fetch** karne ke liye use hoti hai. Isse table ka data change nahi hota — sirf aapko desired columns aur calculations screen par milte hain.

### 3. What is an aggregate function?
Aggregate function multiple rows ki values ko combine karke **ek single summary value** return karta hai. Common examples:
- `SUM(col)` — total nikalta hai
- `COUNT(*)` — total rows count karta hai
- `AVG(col)` — average nikalta hai
- `MIN(col)` / `MAX(col)` — smallest aur largest value nikalta hai

### 4. What is `GROUP BY`?
Jab aapko poori table ka ek total nahi, balki **har category, region, ya month ke liye alag-alag summary** chahiye hoti hai, tab `GROUP BY` use hota hai. Ye rows ko same value wale buckets mein group karta hai, aur phir har bucket par `SUM` / `COUNT` jaise aggregate functions chalte hain.

### 5. Difference between `COUNT(*)` and `COUNT(DISTINCT order_id)`
- `COUNT(*)` **har line item (row)** ko count karta hai (`SALES_CLEAN` mein `9,994` rows hain).
- Ek order mein multiple products ho sakte hain, isliye ek hi `ORDER_ID` kai rows mein repeat ho sakta hai.
- `COUNT(DISTINCT order_id)` duplicate `ORDER_ID`s ko ek hi baar ginta hai, isliye humein exact **`5,009` unique orders** milte hain.

### 6. Difference between `WHERE` and `HAVING`
- `WHERE` **grouping se pehle** individual rows ko filter karta hai (e.g., `WHERE order_date IS NOT NULL`). Ismein `SUM()` ya `COUNT()` use nahi kar sakte.
- `HAVING` **grouping ke baad** grouped buckets ko filter karta hai (e.g., `HAVING SUM(NVL(profit, 0)) < 0` sirf unhi products/subcategories ko rakhta hai jinka total profit negative hai).

### 7. Why use aliases (`AS`)?
`AS` keyword se output columns ko clean, readable naam milte hain (jaise `SUM(NVL(sales, 0))` ki jagah `total_sales`). Iske bina Oracle expression ka raw text header mein dikhata hai, aur `ORDER BY` mein bhi alias use karna easy ho jaata hai.

### 8. Why handle `NULL` values?
SQL mein `NULL` ka matlab "missing / unknown value" hota hai (zero nahi!). `100 + NULL` ya `NULL < 0` unexpected behavior de sakta hai. `NVL(col, 0)` ensure karta hai ki agar kisi future row mein `NULL` aaye toh calculation break na ho.

### 9. Why use `NULLIF` for safe division?
Agar denominator `0` ho jaaye (jaise `total_sales = 0`), toh Oracle **`ORA-01476: divisor is equal to zero`** error throw karega. `NULLIF(SUM(NVL(sales, 0)), 0)` ka matlab hai: agar denominator `0` hai toh use `NULL` bana do. Oracle mein kisi bhi number ko `NULL` se divide karne par crash ki jagah `NULL` return hota hai.

### 10. Difference between Profit and Profit Margin
- **Profit:** Absolute kamai ya nuksan (`Sales - Cost`), currency amount mein (e.g., `$286,397.02`).
- **Profit Margin (%):** `(Total Profit / Total Sales) * 100`. Ye batata hai ki har `$100` ki sale par kitna profit bach raha hai. High sales ka matlab hamesha high profit margin nahi hota (jaise `Furniture` ki sales `$741,999.80` hai, par margin sirf `2.49%` hai).

### 11. Why should negative-profit records be preserved?
Dataset mein `1,871` rows ka `PROFIT` negative hai (e.g., `-6,599.978`). Ye data errors nahi hain, balki **actual business losses** (heavy discounts, high shipping/product cost, loss-making items) ko represent karte hain. Agar inhe delete kar diya toh total profit (`$286,397.02`) artificially inflate ho jaayega aur company apni loss-making categories/products kabhi identify nahi kar paayegi.

---

## Part B: Detailed Walkthrough of All 10 Queries

---

### Query 1: Overall Business KPIs

#### 1. Business Question
Poori company ka high-level health check kya hai — total line items, distinct orders, distinct customers, total sales, total profit, total quantity sold, overall profit margin %, average order value (AOV), aur kitni rows loss (negative profit) mein hain?

#### 2. SQL Code
```sql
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
```

#### 3. Explanation (Simple Hinglish)
- `FROM sales_clean`: Oracle `SALES_CLEAN` table ki saari `9,994` rows read karta hai.
- `COUNT(*) AS total_line_items`: Har row (order line item) ko count karta hai.
- `COUNT(DISTINCT order_id)` aur `COUNT(DISTINCT customer_id)`: Repeated IDs ko hata kar unique orders aur unique customers ginta hai.
- `SUM(NVL(sales, 0))` / `SUM(NVL(profit, 0))` / `SUM(NVL(quantity, 0))`: `NVL` lagakar safely totals nikalta hai, aur `ROUND(..., 2)` decimal ko 2 places tak round karta hai.
- `NULLIF(SUM(NVL(sales, 0)), 0)` aur `NULLIF(COUNT(DISTINCT order_id), 0)`: Agar total sales ya order count zero ho toh division-by-zero error se bachata hai.
- `COUNT(CASE WHEN profit < 0 THEN 1 END)`: Sirf un rows ke liye `1` return karta hai jahan `profit < 0` hai (baaki ke liye `NULL`, jise `COUNT()` ignore kar deta hai) — isse exact negative-profit line items count ho jaate hain.

#### 4. Execution Flow
1. `FROM sales_clean` — poori table load/scan hoti hai.
2. Kyunki `WHERE` ya `GROUP BY` nahi hai, poori table ek single group ban jaati hai.
3. `SELECT` ke saare aggregate functions (`COUNT`, `SUM`, `ROUND`, `NULLIF`, `CASE`) calculate hokar `1` summary row output karte hain.

#### 5. Important Functions
`COUNT(*)`, `COUNT(DISTINCT ...)`, `SUM()`, `NVL()`, `NULLIF()`, `ROUND()`, `CASE WHEN ... THEN 1 END`.

#### 6. Example
Maan lo `sales_clean` mein sirf 3 rows hain:
- Row 1: `ORD-1`, `CUST-A`, `Sales=100`, `Profit=20`, `Qty=2`
- Row 2: `ORD-1`, `CUST-A`, `Sales=50`, `Profit=-10`, `Qty=1`
- Row 3: `ORD-2`, `CUST-B`, `Sales=150`, `Profit=50`, `Qty=3`

Result: `total_line_items = 3`, `distinct_orders = 2`, `distinct_customers = 2`, `total_sales = 300`, `total_profit = 60`, `total_quantity = 6`, `profit_margin_pct = (60/300)*100 = 20.00`, `avg_order_value = 300/2 = 150.00`, `negative_profit_rows = 1`.

#### 7. Result Interpretation (Actual Oracle Output)
Oracle output from [03_business_analysis_results.txt](file:///C:/SalesPerfprmanceDashboard/sql/03_business_analysis_results.txt):
- `TOTAL_LINE_ITEMS = 9,994`
- `DISTINCT_ORDERS = 5,009`
- `DISTINCT_CUSTOMERS = 793`
- `TOTAL_SALES = $2,297,200.86`
- `TOTAL_PROFIT = $286,397.02`
- `TOTAL_QUANTITY = 37,873`
- `PROFIT_MARGIN_PCT = 12.47%`
- `AVG_ORDER_VALUE = $458.61`
- `NEGATIVE_PROFIT_ROWS = 1,871`

#### 8. Business Insight
Business overall profitable hai (`12.47%` margin, `$286,397.02` net profit), aur har customer average ~6.3 orders (`5,009 / 793`) place karta hai. Lekin `1,871` line items (`18.72%` rows) loss mein gaye hain — ye batata hai ki top-line growth ke saath loss-making transactions par dhyan dena zaroori hai. Ye KPIs cause nahi batate, sirf overall baseline dikhate hain.

#### 9. Viva Questions
- **Q:** `COUNT(*)` aur `COUNT(DISTINCT order_id)` same kyun nahi hain?
  **A:** Ek order mein multiple products (line items) ho sakte hain, isliye `9,994` rows mein `5,009` unique orders hain.
- **Q:** `COUNT(CASE WHEN profit < 0 THEN 1 END)` kaise kaam karta hai?
  **A:** `COUNT(expr)` sirf non-NULL values ginta hai. Jab `profit >= 0` hota hai, `CASE` (bina `ELSE` ke) `NULL` deta hai aur count nahi hota.

#### 10. Common Mistakes
- `AVG(sales)` ko Average Order Value samajh lena — `AVG(sales)` per line item average deta hai, jabki AOV `SUM(sales) / COUNT(DISTINCT order_id)` hota hai.
- `SUM(profit) / SUM(sales)` mein `NULLIF(..., 0)` na lagana.

---

### Query 2: Sales, Profit, Quantity, and Profit Margin by Category

#### 1. Business Question
Kaunsi product category (`Technology`, `Furniture`, `Office Supplies`) sabse zyada sales aur profit laati hai, aur kis category ka margin weak hai?

#### 2. SQL Code
```sql
SELECT NVL(category, 'Unknown')                                              AS category,
       COUNT(DISTINCT order_id)                                              AS distinct_orders,
       SUM(NVL(quantity, 0))                                                 AS total_quantity,
       ROUND(SUM(NVL(sales, 0)), 2)                                          AS total_sales,
       ROUND(SUM(NVL(profit, 0)), 2)                                         AS total_profit,
       ROUND((SUM(NVL(profit, 0)) / NULLIF(SUM(NVL(sales, 0)), 0)) * 100, 2) AS profit_margin_pct
FROM sales_clean
GROUP BY NVL(category, 'Unknown')
ORDER BY total_sales DESC;
```

#### 3. Explanation (Simple Hinglish)
- `NVL(category, 'Unknown')`: Agar kisi row mein `category` missing ho toh usko `'Unknown'` group mein daalta hai.
- `GROUP BY NVL(category, 'Unknown')`: Table ko 3 category buckets mein divide karta hai.
- Har bucket mein `distinct_orders`, `total_quantity`, `total_sales`, `total_profit`, aur `profit_margin_pct` calculate hota hai.
- `ORDER BY total_sales DESC`: Highest sales wali category ko sabse upar dikhata hai.

#### 4. Execution Flow
1. `FROM sales_clean` — saari rows read hoti hain.
2. `GROUP BY NVL(category, 'Unknown')` — 3 groups bante hain.
3. `SELECT` — har group par aggregations aur margin formula chalta hai.
4. `ORDER BY total_sales DESC` — output ko sales ke descending order mein sort karta hai.

#### 5. Important Functions
`NVL()`, `GROUP BY`, `COUNT(DISTINCT ...)`, `SUM()`, `NULLIF()`, `ROUND()`, `ORDER BY ... DESC`.

#### 6. Example
Suppose `Technology` ki 2 rows (`Sales=500, Profit=100` aur `Sales=500, Profit=50`) aur `Furniture` ki 1 row (`Sales=800, Profit=16`) hain.
Grouping ke baad `Technology` (`Sales=1000, Profit=150, Margin=15%`) pehle aayega aur `Furniture` (`Sales=800, Profit=16, Margin=2%`) baad mein.

#### 7. Result Interpretation (Actual Oracle Output)
| Category | Distinct Orders | Total Quantity | Total Sales | Total Profit | Margin % |
|---|---:|---:|---:|---:|---:|
| Technology | 1,544 | 6,939 | $836,154.03 | $145,454.95 | 17.40% |
| Furniture | 1,764 | 8,028 | $741,999.80 | $18,451.27 | 2.49% |
| Office Supplies | 3,742 | 22,906 | $719,047.03 | $122,490.80 | 17.04% |

*(Note: Teeno categories ke `distinct_orders` ka sum `7,050` hai jo `5,009` se zyada hai, kyunki ek hi order mein multiple categories ke items ho sakte hain.)*

#### 8. Business Insight
Teeno categories ka revenue lagbhag similar range (`$719K–$836K`) mein hai, par `Furniture` ka profit margin sirf `2.49%` hai jabki `Technology` (`17.40%`) aur `Office Supplies` (`17.04%`) kaafi zyada profitable hain. Isse pata chalta hai ki `Furniture` mein sub-category level par margin pressure check karna chahiye (jo Query 5 aur 9A mein dikhega).

#### 9. Viva Questions
- **Q:** Category-wise distinct orders ka sum total `5,009` se zyada kyun hai?
  **A:** Ek customer ek hi `ORDER_ID` mein Technology aur Office Supplies dono khareed sakta hai, isliye woh order dono groups mein count hota hai.
- **Q:** `SELECT` aur `GROUP BY` dono mein `NVL(category, 'Unknown')` kyun likha?
  **A:** Oracle rule ke according `SELECT` mein jo non-aggregated column/expression hai, wahi exact expression `GROUP BY` mein hona zaroori hai (`ORA-00979` se bachne ke liye).

#### 10. Common Mistakes
- `GROUP BY category` likh kar `SELECT NVL(category, 'Unknown')` likh dena (ispar Oracle `ORA-00979: not a GROUP BY expression` error deta hai).
- Category order counts ko add karke overall orders bol dena.

---

### Query 3: Sales and Profit by Region

#### 1. Business Question
Charon geographical regions (`West`, `East`, `Central`, `South`) mein sales, profit, aur margin performance kaisi hai?

#### 2. SQL Code
```sql
SELECT NVL(region, 'Unknown')                                                AS region,
       COUNT(DISTINCT order_id)                                              AS distinct_orders,
       SUM(NVL(quantity, 0))                                                 AS total_quantity,
       ROUND(SUM(NVL(sales, 0)), 2)                                          AS total_sales,
       ROUND(SUM(NVL(profit, 0)), 2)                                         AS total_profit,
       ROUND((SUM(NVL(profit, 0)) / NULLIF(SUM(NVL(sales, 0)), 0)) * 100, 2) AS profit_margin_pct
FROM sales_clean
GROUP BY NVL(region, 'Unknown')
ORDER BY total_sales DESC;
```

#### 3. Explanation (Simple Hinglish)
Query 2 ki tarah hi hai, bas grouping key `category` ki jagah `region` hai. Har region ke distinct orders, quantity, total sales, total profit, aur profit margin % nikal kar highest-sales region sabse upar sort hota hai.

#### 4. Execution Flow
1. `FROM sales_clean` — table scan.
2. `GROUP BY NVL(region, 'Unknown')` — 4 region groups.
3. `SELECT` — har region ke totals aur margin % compute hote hain.
4. `ORDER BY total_sales DESC` — top revenue region sabse pehle.

#### 5. Important Functions
`NVL()`, `GROUP BY`, `COUNT(DISTINCT ...)`, `SUM()`, `NULLIF()`, `ROUND()`, `ORDER BY`.

#### 6. Example
Agar `West` mein 2 orders (`$400` sales, `$60` profit) aur `Central` mein 2 orders (`$300` sales, `$15` profit) hain, toh `West` `15%` margin ke saath upar aayega aur `Central` `5%` margin ke saath neeche.

#### 7. Result Interpretation (Actual Oracle Output)
| Region | Distinct Orders | Total Quantity | Total Sales | Total Profit | Margin % |
|---|---:|---:|---:|---:|---:|
| West | 1,611 | 12,266 | $725,457.82 | $108,418.45 | 14.94% |
| East | 1,401 | 10,618 | $678,781.24 | $91,522.78 | 13.48% |
| Central | 1,175 | 8,780 | $501,239.89 | $39,706.36 | 7.92% |
| South | 822 | 6,209 | $391,721.91 | $46,749.43 | 11.93% |

*(Note: Region ke distinct orders ka sum `1,611 + 1,401 + 1,175 + 822 = 5,009` exact match karta hai kyunki har order ek hi region ka hota hai.)*

#### 8. Business Insight
`West` sales aur profit dono mein number 1 hai (`14.94%` margin). `Central` mein sales `South` se `$109K` zyada hone ke bawajood profit `South` se kam hai (`$39,706.36` vs `$46,749.43`, margin sirf `7.92%`). Ye sirf regional performance difference dikhata hai; exact reason (discounting, product mix, ya shipping) alag investigation maangta hai.

#### 9. Viva Questions
- **Q:** Yahan region ke distinct orders add karne par exact `5,009` kyun aate hain, jabki category mein nahi aate?
  **A:** Ek order ek hi customer location/region mein ship hota hai, jabki ek order mein multiple categories ke products ho sakte hain.

#### 10. Common Mistakes
- `ORDER BY` mein `SUM(sales)` aur `profit` ka difference confuse karna (e.g., `Central` sales mein 3rd hai par profit mein 4th).

---

### Query 4: Monthly Sales and Profit Trends

#### 1. Business Question
2014 se 2017 ke beech har mahine (monthly) sales, profit, aur order volume kaise grow ya fluctuate hue hain?

#### 2. SQL Code
```sql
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
```

#### 3. Explanation (Simple Hinglish)
- `WHERE order_date IS NOT NULL`: Grouping se pehle ensure karta hai ki koi missing-date row alag blank group na banaye.
- `TRUNC(order_date, 'MM')`: Har `ORDER_DATE` ko uske mahine ke **1st day** par truncate karta hai (jaise `'2016-11-08'` aur `'2016-11-25'` dono `'2016-11-01'` ban jaate hain). Isse same mahine ki saari rows ek group mein aa jaati hain.
- `ORDER BY order_month ASC`: Chronological order (Jan 2014 se Dec 2017) mein sort karta hai.

#### 4. Execution Flow
1. `FROM sales_clean` — saari rows read hoti hain.
2. `WHERE order_date IS NOT NULL` — null dates filter out hoti hain.
3. `GROUP BY TRUNC(order_date, 'MM')` — har year-month ke liye ek group (`48` groups).
4. `SELECT` — har month ke KPIs compute hote hain.
5. `ORDER BY order_month ASC` — date ke ascending order mein sort hota hai.

#### 5. Important Functions
`TRUNC(date, 'MM')`, `WHERE ... IS NOT NULL`, `GROUP BY`, `COUNT(DISTINCT ...)`, `SUM()`, `NULLIF()`, `ROUND()`, `ORDER BY ... ASC`.

#### 6. Example
- `'2016-11-08'` (`Sales=200`) -> `TRUNC(..., 'MM')` = `'2016-11-01'`
- `'2016-11-20'` (`Sales=300`) -> `TRUNC(..., 'MM')` = `'2016-11-01'`
- `'2016-12-02'` (`Sales=150`) -> `TRUNC(..., 'MM')` = `'2016-12-01'`
Result: 2 rows — `2016-11-01` (`$500`) aur `2016-12-01` (`$150`).

#### 7. Result Interpretation (Actual Oracle Output)
- Total **`48` monthly groups** (`2014-01-01` se `2017-12-01`).
- **Peak monthly sales:** `2017-11-01` (`$118,447.83`, `261` orders, `1,840` units, `$9,690.10` profit, `8.18%` margin).
- **Peak monthly profit:** `2016-12-01` (`$17,885.31` profit on `$96,999.04` sales, `18.44%` margin).
- **Negative-profit months (2):** `2014-07-01` (`-$841.48` profit on `$33,946.39` sales, `-2.48%` margin) aur `2015-01-01` (`-$3,281.01` profit on `$18,174.08` sales, `-18.05%` margin).

#### 8. Business Insight
Sales mein har saal Q4 (September–December) mein strong seasonal spike dikhta hai (especially Nov/Dec). Lekin high sales wale mahine hamesha highest margin nahi dete (`2017-11` mein sales record `$118,447.83` thi, par margin `8.18%` tha, jabki `2016-10` mein `27.21%` aur `2016-12` mein `18.44%` tha).

#### 9. Viva Questions
- **Q:** `TO_CHAR(order_date, 'YYYY-MM')` ke bajaye `TRUNC(order_date, 'MM')` kyun better hai?
  **A:** `TRUNC(order_date, 'MM')` actual `DATE` datatype return karta hai, isliye sorting aur Power BI/time calculations cleanly chronological rehte hain. (Aur `TO_CHAR(..., 'MON')` use karne par saal mix ho jaate hain!)
- **Q:** `EXTRACT(MONTH FROM order_date)` akela use karne mein kya galti hogi?
  **A:** Wo 2014, 2015, 2016, aur 2017 ke saare January ko ek saath merge kar dega, jisse 48 ki jagah sirf 12 rows milengi.

#### 10. Common Mistakes
- Sirf month number par group kar dena (year ignore karna).
- `TO_CHAR(order_date, 'MM-YYYY')` par `ORDER BY` kar dena — string sorting se `'01-2015'` `'02-2014'` se pehle aa jaata hai!

---

### Query 5: Sales and Profit by Product Subcategory

#### 1. Business Question
Har `Category` ke andar kaunsi `Sub-Category` sabse zyada profit kama rahi hai aur kaunsi loss mein chal rahi hai?

#### 2. SQL Code
```sql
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
```

#### 3. Explanation (Simple Hinglish)
- Yahan `GROUP BY` mein 2 columns hain: `category` aur `sub_category`. Isse har subcategory ke saath uski parent category bhi clearly dikhti hai.
- `ORDER BY total_profit DESC`: Sabse zyada profit dene wali subcategories upar aur loss-making subcategories sabse neeche aati hain.

#### 4. Execution Flow
1. `FROM sales_clean` — poori table scan.
2. `GROUP BY NVL(category, 'Unknown'), NVL(sub_category, 'Unknown')` — `17` subcategory groups.
3. `SELECT` — totals aur margin % compute.
4. `ORDER BY total_profit DESC` — profit ke descending order mein sort.

#### 5. Important Functions
Multi-column `GROUP BY`, `NVL()`, `COUNT(DISTINCT ...)`, `SUM()`, `NULLIF()`, `ROUND()`, `ORDER BY ... DESC`.

#### 6. Example
`Furniture` ke andar `Chairs` profit mein (`+26,590.17`) aur `Tables` loss mein (`-17,725.48`) hain — dono alag rows ban kar sort honge.

#### 7. Result Interpretation (Actual Oracle Output)
- **17 subcategories total:**
  - **Top 3 by Profit:** `Copiers` (`$55,617.82`, `37.20%` margin), `Phones` (`$44,515.73`, `13.49%`), `Accessories` (`$41,936.64`, `25.05%`).
  - **Highest Margin %:** `Labels` (`44.42%`), `Paper` (`43.39%`), `Envelopes` (`42.27%`).
  - **High Sales, Tiny Margin:** `Machines` (`$189,238.63` sales par sirf `$3,384.76` profit, `1.79%` margin).
  - **Bottom 3 (Negative Profit):** `Supplies` (`-$1,189.10`), `Bookcases` (`-$3,472.56`), `Tables` (`-$17,725.48`).

#### 8. Business Insight
Query 2 mein `Furniture` ka margin (`2.49%`) weak dikha tha — Query 5 dikhata hai ki `Furniture` ke andar `Chairs` (`+$26,590.17`) aur `Furnishings` (`+$13,059.14`) profitable hain, par `Tables` (`-$17,725.48`) aur `Bookcases` (`-$3,472.56`) category ke overall profit ko neeche kheench rahe hain.

#### 9. Viva Questions
- **Q:** `SELECT` mein `category` dikhane ke liye use `GROUP BY` mein daalna kyun zaroori hai?
  **A:** SQL rule ke according har non-aggregated `SELECT` column `GROUP BY` mein hona chahiye (bhale hi ek subcategory ek hi category mein ho).

#### 10. Common Mistakes
- `category` ko `SELECT` mein rakhna par `GROUP BY` mein sirf `sub_category` likhna (`ORA-00979` error).

---

### Query 6: Sales, Profit, and Distinct Orders by Customer Segment

#### 1. Business Question
Teeno customer segments (`Consumer`, `Corporate`, `Home Office`) mein se kaun sabse zyada orders aur sales deta hai, aur kiska average order value aur profit margin better hai?

#### 2. SQL Code
```sql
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
```

#### 3. Explanation (Simple Hinglish)
- `GROUP BY NVL(segment, 'Unknown')`: Har customer segment ko alag bucket mein group karta hai.
- `COUNT(DISTINCT customer_id)`: Har segment mein kitne unique customers hain wo batata hai.
- `avg_order_value`: Segment ki total sales ko uske distinct orders se safely divide (`NULLIF`) karke per-order spend nikalta hai.

#### 4. Execution Flow
1. `FROM sales_clean` — table scan.
2. `GROUP BY NVL(segment, 'Unknown')` — 3 segment groups.
3. `SELECT` — distinct counts, totals, margin %, aur AOV calculate hote hain.
4. `ORDER BY total_sales DESC` — top segment upar.

#### 5. Important Functions
`NVL()`, `GROUP BY`, `COUNT(DISTINCT ...)`, `SUM()`, `NULLIF()`, `ROUND()`, `ORDER BY`.

#### 6. Example
Agar `Consumer` ke 2 orders (`$400`) aur `Corporate` ka 1 order (`$500`) hai, toh `Corporate` ki `total_sales` aur `AOV` zyada hogi, par `Consumer` ke `distinct_orders` zyada honge.

#### 7. Result Interpretation (Actual Oracle Output)
| Segment | Distinct Orders | Distinct Customers | Total Sales | Total Profit | Margin % | Avg Order Value |
|---|---:|---:|---:|---:|---:|---:|
| Consumer | 2,586 | 409 | $1,161,401.35 | $134,119.21 | 11.55% | $449.11 |
| Corporate | 1,514 | 236 | $706,146.37 | $91,979.13 | 13.03% | $466.41 |
| Home Office | 909 | 148 | $429,653.15 | $60,298.68 | 14.03% | $472.67 |

*(Note: Segment distinct customers `409 + 236 + 148 = 793` aur distinct orders `2,586 + 1,514 + 909 = 5,009` exact total se match karte hain.)*

#### 8. Business Insight
`Consumer` volume aur revenue (~50.6% of total sales) mein sabse bada segment hai, jabki `Home Office` sabse chhota segment hone ke bawajood highest profit margin (`14.03%`) aur highest AOV (`$472.67`) show karta hai.

#### 9. Viva Questions
- **Q:** `AVG(sales)` ki jagah `SUM(sales) / COUNT(DISTINCT order_id)` kyun use kiya AOV ke liye?
  **A:** Ek order mein multiple rows hoti hain; `AVG(sales)` line-item average deta hai, order-level average nahi.

#### 10. Common Mistakes
- `SUM(sales) / COUNT(*)` ko Average Order Value likh dena.

---

### Query 7: Discount Ranges and Observed Relationship with Profit

#### 1. Business Question
Alag-alag discount bands (`0%`, `0%–20%`, `20%–40%`, `>40%`) mein observed sales, total profit, average profit per line item, profit margin %, aur loss-making rows ki sankhya kaisi dikhti hai?

#### 2. SQL Code
```sql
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
```

#### 3. Explanation (Simple Hinglish)
- `WITH discount_bands AS (...)` ek **CTE (Common Table Expression)** hai — ek temporary named result jismein har row ke numeric `discount` ko readable `discount_range` label mein convert kiya gaya hai (`CASE` ke through).
- `CASE` mein `1.`, `2.`, `3.`, `4.` prefix lagaya gaya hai taaki `ORDER BY discount_range ASC` natural logical order (`0%` -> `Low` -> `Medium` -> `High`) mein sort kare (alphabetical glitch ke bina).
- Phir outer query `discount_range` par `GROUP BY` karke `line_items`, `distinct_orders`, `total_sales`, `total_profit`, `avg_profit_per_item`, `profit_margin_pct`, aur `negative_profit_rows` calculate karti hai.

#### 4. Execution Flow
1. CTE `discount_bands` evaluate hota hai: `FROM sales_clean` read karke har row ko `CASE` se ek `discount_range` label milta hai.
2. Outer `FROM discount_bands` us labeled data ko read karta hai.
3. `GROUP BY discount_range` — 4 discount buckets bante hain.
4. `SELECT` — har bucket ke aggregates, `AVG`, `NULLIF`, aur negative count compute hote hain.
5. `ORDER BY discount_range ASC` — bands ko `1` se `4` order mein sort karta hai.

#### 5. Important Functions
`WITH` (CTE), `CASE WHEN ... THEN ... ELSE ... END`, `AVG()`, `COUNT(*)`, `COUNT(DISTINCT ...)`, `SUM()`, `NVL()`, `NULLIF()`, `ROUND()`.

#### 6. Example
- Row A: `discount = 0` -> `'1. No Discount (0%)'`, `profit = +50`
- Row B: `discount = 0.2` -> `'2. Low (0% - 20%]'`, `profit = +10`
- Row C: `discount = 0.6` -> `'4. High (> 40%)'`, `profit = -80`
Grouping ke baad har band ka average profit aur negative row count alag dikhega.

#### 7. Result Interpretation (Actual Oracle Output)
| Discount Range | Line Items | Distinct Orders | Total Sales | Total Profit | Avg Profit / Item | Margin % | Neg-Profit Rows |
|---|---:|---:|---:|---:|---:|---:|---:|
| 1. No Discount (0%) | 4,798 | 2,644 | $1,087,908.47 | $320,987.60 | $66.90 | 29.51% | 0 |
| 2. Low (0% - 20%] | 3,803 | 2,507 | $846,522.24 | $100,785.47 | $26.50 | 11.91% | 523 |
| 3. Medium (20% - 40%] | 460 | 400 | $234,137.90 | -$35,817.47 | -$77.86 | -15.30% | 415 |
| 4. High (> 40%) | 933 | 737 | $128,632.25 | -$99,558.59 | -$106.71 | -77.40% | 933 |

#### 8. Business Insight
Data mein ek strong **observed association** dikhti hai: jaise-jaise discount band badhta hai, profit margin (`29.51%` -> `11.91%` -> `-15.30%` -> `-77.40%`) ghat-ta jaata hai aur negative-profit rows ka share (`0%` -> `13.75%` -> `90.22%` -> `100%`) badhta jaata hai.
**Important caveat:** Ye sirf observed relationship hai — ye **prove nahi karta** ki sirf discount hi losses ka akela cause hai (ho sakta hai slow-moving, high-cost, ya regional shipping items par hi zyada discount diya gaya ho).

#### 9. Viva Questions
- **Q:** CTE (`WITH`) kyun use kiya jab `CASE` direct `GROUP BY` mein bhi likh sakte the?
  **A:** CTE use karne se poora `CASE` block do baar copy-paste nahi karna padta, query clean rehti hai, aur maintenance errors kam hote hain.
- **Q:** Kya is query se hum bol sakte hain ki discount dene se loss hota hai?
  **A:** Nahi — SQL summary correlation/association dikhati hai, causation prove nahi karti.

#### 10. Common Mistakes
- `discount` values ko percentage (`20`, `40`) samajh kar `discount <= 20` likh dena, jabki CSV/table mein `discount` decimal (`0.0` se `0.8`) mein stored hai!
- `0.20` ko do bands mein (`<= 0.20` aur `>= 0.20`) overlap kar dena.

---

### Query 8: Top 10 Products by Sales

#### 1. Business Question
Revenue ke hisaab se sabse zyada bikne wale Top 10 products kaunse hain, aur kya top-selling products profit bhi kama rahe hain?

#### 2. SQL Code
```sql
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
```

#### 3. Explanation (Simple Hinglish)
- `GROUP BY product_id, product_name`: Har `(product_id, product_name)` combination ko ek distinct product group maanta hai (kyunki dataset mein `32` `PRODUCT_ID`s aise hain jo multiple `PRODUCT_NAME`s par reused hain).
- `ORDER BY total_sales DESC`: Sabse zyada sales wale products upar laata hai.
- `FETCH FIRST 10 ROWS ONLY`: Oracle 12c+ / 26ai ka standard clause jo sorted result mein se sirf pehli `10` rows return karta hai.

#### 4. Execution Flow
1. `FROM sales_clean` — table scan.
2. `GROUP BY product_id, product_name` — `1,894` product groups bante hain.
3. `SELECT` — har product ke totals aur margin % compute hote hain.
4. `ORDER BY total_sales DESC` — saare `1,894` products sales ke hisaab se sort hote hain.
5. `FETCH FIRST 10 ROWS ONLY` — sorting ke baad top `10` rows return hoti hain. *(Dhyan rahe: `FETCH FIRST` sorting ke BAAD chalta hai, pehle nahi!)*

#### 5. Important Functions
`GROUP BY`, `COUNT(DISTINCT ...)`, `SUM()`, `NVL()`, `NULLIF()`, `ROUND()`, `ORDER BY ... DESC`, `FETCH FIRST 10 ROWS ONLY`.

#### 6. Example
Suppose 12 products hain. Query pehle saare 12 ko group aur sort karegi, aur phir `FETCH FIRST 10 ROWS ONLY` rank #1 se #10 tak return karegi.

#### 7. Result Interpretation (Actual Oracle Output)
- **#1 Product:** `Canon imageCLASS 2200 Advanced Copier` (`TEC-CO-10004722`) — `5` orders, `20` units, **`$61,599.82` sales**, **`$25,199.93` profit** (`40.91%` margin).
- **Top 10 mein Loss-Making / Break-Even Products:**
  - #3 `Cisco TelePresence System EX90 Videoconferencing Unit` (`TEC-MA-10002412`): `$22,638.48` sales par **`-$1,811.08` profit** (`-8.00%`).
  - #4 `HON 5400 Series Task Chairs for Big and Tall` (`FUR-CH-10002024`): `$21,870.58` sales par **`$0.00` profit** (`0%`).
  - #9 `GBC DocuBind P400 Electric Binding System` (`OFF-BI-10004995`): `$17,965.07` sales par **`-$1,878.17` profit** (`-10.45%`).
  - #10 `High Speed Automatic Electric Letter Opener` (`OFF-SU-10000151`): `$17,030.31` sales par **`-$262.00` profit** (`-1.54%`).

#### 8. Business Insight
Sirf top revenue dekh kar product ko successful maan lena risky ho sakta hai: Top 10 revenue-generating products mein se `3` products net loss mein aur `1` exact break-even (`$0`) par hain.

#### 9. Viva Questions
- **Q:** `ROWNUM <= 10` directly `WHERE` mein lagane aur `ORDER BY ... FETCH FIRST 10 ROWS ONLY` mein kya farq hai?
  **A:** `WHERE ROWNUM <= 10` sorting se **pehle** random 10 rows pick kar leta hai (galat result!). `FETCH FIRST 10 ROWS ONLY` `ORDER BY` ke **baad** top 10 rows deta hai.

#### 10. Common Mistakes
- `WHERE ROWNUM <= 10` bina subquery ke use kar lena.
- Sirf `product_name` par group kar dena jab `product_id` bhi chahiye ho (ya IDs check kiye bina assume kar lena ki `1 PRODUCT_ID = 1 PRODUCT_NAME`).

---

### Query 9A: Subcategories with Negative Total Profit

#### 1. Business Question
Kaunsi product subcategories overall net loss (negative total profit) mein chal rahi hain?

#### 2. SQL Code
```sql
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
```

#### 3. Explanation (Simple Hinglish)
- `GROUP BY category, sub_category`: Pehle 17 subcategories ke groups bante hain.
- `HAVING SUM(NVL(profit, 0)) < 0`: Grouping ke baad sirf unhi subcategories ko filter karta hai jinka **combined net profit** zero se kam hai.
- `ORDER BY total_profit ASC`: Sabse bada loss (`-17,725.48`) sabse upar dikhata hai (`ASC` mein sabse negative number sabse chhota hota hai, isliye upar aata hai!).

#### 4. Execution Flow
1. `FROM sales_clean` — saari rows read hoti hain.
2. `GROUP BY NVL(category, 'Unknown'), NVL(sub_category, 'Unknown')` — `17` groups bante hain.
3. `HAVING SUM(NVL(profit, 0)) < 0` — `14` profitable groups drop hokar sirf `3` loss-making groups bachte hain.
4. `SELECT` — columns format aur round hote hain.
5. `ORDER BY total_profit ASC` — worst loss upar.

#### 5. Important Functions
`GROUP BY`, `HAVING`, `SUM()`, `NVL()`, `NULLIF()`, `ROUND()`, `ORDER BY ... ASC`.

#### 6. Example
Suppose 3 subcategories hain: `Chairs (+26,590)`, `Bookcases (-3,473)`, `Tables (-17,725)`. `HAVING SUM(profit) < 0` `Chairs` ko hata dega aur `Tables` (`-17,725`) ko #1 par aur `Bookcases` (`-3,473`) ko #2 par dikhayega.

#### 7. Result Interpretation (Actual Oracle Output)
| Category | Sub-Category | Distinct Orders | Total Quantity | Total Sales | Total Profit | Margin % |
|---|---|---:|---:|---:|---:|---:|
| Furniture | Tables | 307 | 1,241 | $206,965.53 | -$17,725.48 | -8.56% |
| Furniture | Bookcases | 224 | 868 | $114,880.00 | -$3,472.56 | -3.02% |
| Office Supplies | Supplies | 187 | 647 | $46,673.54 | -$1,189.10 | -2.55% |

#### 8. Business Insight
In 3 subcategories par milakar `$368,519.07` ki sales hui, par combined net loss **`-$22,387.14`** raha. `Tables` akela sabse bada subcategory-level drag hai (`-$17,725.48`), jo explain karta hai ki `Furniture` ka overall margin sirf `2.49%` kyun hai.

#### 9. Viva Questions
- **Q:** Yahan `WHERE profit < 0` kyun nahi lagaya `HAVING` ki jagah?
  **A:** `WHERE profit < 0` lagane se positive-profit rows hat jaati aur kisi subcategory ka **net total profit** nahi milta (e.g., koi subcategory overall profitable hote hue bhi galat tarike se list mein aa jaati).
- **Q:** `HAVING total_profit < 0` kyun kaam nahi karta Oracle mein?
  **A:** Kyunki `HAVING` logically `SELECT` se **pehle** run hota hai, isliye `SELECT` ka alias `total_profit` `HAVING` mein available nahi hota.

#### 10. Common Mistakes
- `HAVING` mein column alias use karna (`ORA-00904: "TOTAL_PROFIT": invalid identifier`).
- `WHERE profit < 0` use karke partial loss calculate kar dena instead of net subcategory profit.

---

### Query 9B: Products with Negative Total Profit

#### 1. Business Question
Individual product level par kaunse products ka overall total profit negative hai (biggest net losses first)?

#### 2. SQL Code
```sql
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
```

#### 3. Explanation (Simple Hinglish)
- `GROUP BY product_id, product_name`: Har `(product_id, product_name)` pair ka combined sales aur profit calculate hota hai.
- `HAVING SUM(NVL(profit, 0)) < 0`: Sirf unhi product pairs ko rakhta hai jinka exact decimal `SUM(profit)` zero se kam hai.
- `ORDER BY total_profit ASC`: Sabse bada negative profit (`-$8,879.97`) sabse upar aata hai.

#### 4. Execution Flow
1. `FROM sales_clean` — poori table read.
2. `GROUP BY product_id, product_name` — `1,894` product groups.
3. `HAVING SUM(NVL(profit, 0)) < 0` — exact Oracle `NUMBER(12, 4)` arithmetic se `304` negative-profit product rows filter hoti hain (break-even `0.0000` rows automatically exclude hoti hain).
4. `SELECT` — aggregated metrics aur margin % compute.
5. `ORDER BY total_profit ASC` — worst loss se smallest loss tak sort.

#### 5. Important Functions
Multi-column `GROUP BY`, `HAVING`, `SUM()`, `NVL()`, `NULLIF()`, `ROUND()`, `ORDER BY ... ASC`.

#### 6. Example
Agar Product X 2 baar bika (`+20` aur `-50`), toh net profit `-30 < 0` hai -> Query 9B mein aayega. Agar Product Y 2 baar bika (`+20` aur `-20`), toh net profit `0` hai -> Query 9B mein **nahi** aayega.

#### 7. Result Interpretation (Actual Oracle Output)
- **Total returned:** **`304` rows** (loss-making `(product_id, product_name)` pairs).
- **Top 5 worst net-loss products:**
  1. `TEC-MA-10000418` — `Cubify CubeX 3D Printer Double Head Print`: `-$8,879.97` (`-80.00%` margin, `$11,099.96` sales)
  2. `TEC-MA-10000822` — `Lexmark MX611dhe Monochrome Laser Printer`: `-$4,589.97` (`-27.27%` margin, `$16,829.90` sales)
  3. `TEC-MA-10004125` — `Cubify CubeX 3D Printer Triple Head Print`: `-$3,839.99` (`-48.00%` margin, `$7,999.98` sales)
  4. `FUR-TA-10000198` — `Chromcraft Bull-Nose Wood Oval Conference Tables & Bases`: `-$2,876.12` (`-29.00%` margin, `$9,917.64` sales)
  5. `FUR-TA-10001889` — `Bush Advantage Collection Racetrack Conference Table`: `-$1,934.40` (`-20.27%` margin, `$9,544.73` sales)
- **Important dataset note:** `TEC-MA-10001148` output mein 2 baar aata hai (`Swingline SM12-08 MicroCut Jam Free Shredder` at `-$447.99` aur `Okidata MB491 Multifunction Printer` at `-$434.13`) kyunki source data mein ek hi `PRODUCT_ID` do alag products par assigned hai.

#### 8. Business Insight
Even `Technology` (jiska overall margin `17.40%` hai) ke andar `Cubify CubeX 3D Printer` aur `Lexmark` printers jaise high-ticket `Machines` items par heavy net losses hain. Isse dikhta hai ki sirf category-level numbers kaafi nahi hote — SKU-level review zaroori hai.

#### 9. Viva Questions
- **Q:** Query 9B mein `304` rows kyun aayin jabki pehle Python/Pandas float check mein `306` dikh rahi thin?
  **A:** Do products (`FUR-CH-10004289` aur `OFF-SU-10003505`) ka exact profit sum `0.0000` hai. Python `float64` binary rounding se `-4.44e-15` aur `-3.55e-15` dikh raha tha, jabki Oracle `NUMBER(12, 4)` exact decimal arithmetic karta hai aur unhe `0` maan kar `HAVING < 0` se sahi tarike se exclude karta hai.
- **Q:** `PRODUCT_ID` ke saath `PRODUCT_NAME` bhi `GROUP BY` mein kyun rakha?
  **A:** Source dataset mein `32` `PRODUCT_ID`s ek se zyada product names par reused hain (jaise `TEC-MA-10001148`). Dono par group karne se alag products galti se merge nahi hote.

#### 10. Common Mistakes
- `ORDER BY total_profit DESC` likh dena (isse smallest loss `-$0.16` sabse upar chala jaata hai, biggest loss nahi).
- Binary floating-point rounding dust (`-1e-15`) ko true negative profit maan lena.
