# Power BI Implementation Guide (SALES_APP.SALES_CLEAN)

This step-by-step guide prepares the interactive **Sales Performance Dashboard** in Power BI Desktop using your existing Oracle table `SALES_APP.SALES_CLEAN` in `FREEPDB1`.

---

## 1. Verified Prerequisites & Remaining Checks

### Verified on This Machine
- **Power BI Desktop:** Installed (`Microsoft.MicrosoftPowerBIDesktop` `2.160.1151.0`, `x64`, Microsoft Store app).
- **Oracle Managed Provider:** `Oracle.ManagedDataAccess.dll` is bundled inside Power BI Desktop's `ADO.NET Providers` directory.
- **Oracle ODBC Driver:** `Oracle in OraDB23Home1` is installed on Windows.
- **Oracle Database & Table:** `SALES_APP.SALES_CLEAN` (`9,994` rows) is live and validated in `FREEPDB1` listening on `172.16.38.223:1521` (and aliased as `SALES_PDB` in [tnsnames.ora](file:///C:/SalesPerfprmanceDashboard/sql/tnsnames.ora)).

### Prerequisites Still to Check Interactively
1. **Test Oracle Connection inside Power BI Desktop:** Verify that **Get Data -> Database -> Oracle database** connects cleanly to `172.16.38.223:1521/FREEPDB1` as `SALES_APP` in **Import** mode.
   - *(Fallback if the native Oracle connector reports a client/ODP error: use **Get Data -> Other -> ODBC** with the verified `Oracle in OraDB23Home1` driver or point Power BI to the `SALES_PDB` TNS alias with `TNS_ADMIN=C:\SalesPerfprmanceDashboard\sql`.)*
2. **Wi-Fi IPv4 Note:** The listener currently binds to `172.16.38.223` (your current Wi-Fi IPv4 address). If your laptop switches Wi-Fi networks and receives a new DHCP IP before refreshing Power BI, update the connection/listener IP or connect when on the same network. Once loaded in **Import** mode, visuals and slicers work offline inside `.pbix`.

---

## 2. Connecting Power BI Desktop to `FREEPDB1`

1. Open **Power BI Desktop**.
2. Click **Home -> Get Data -> More... -> Database -> Oracle database -> Connect**.
3. Enter **Server:** `172.16.38.223:1521/FREEPDB1`
4. Choose **Data Connectivity mode:** **Import** (recommended for a `9,994`-row college dataset — fast visuals, full DAX support, works offline after refresh).
5. Expand **Advanced options** if needed (leave SQL statement blank to load `SALES_CLEAN` directly). Click **OK**.
6. Under **Database** authentication:
   - **User name:** `SALES_APP`
   - **Password:** enter your `SALES_APP` password (Power BI stores credentials encrypted in local Windows user credential cache, not inside the `.pbix` file).
   - Click **Connect**.
7. In **Navigator**, expand `SALES_APP`, select **`SALES_CLEAN`**, check the preview (`ROW_ID`, `ORDER_ID`, `ORDER_DATE`, etc.), and click **Transform Data** (Power Query Editor) to verify column types before loading.

### Power Query Type Verification (Before "Close & Apply")
Confirm Power Query assigns:
- `ORDER_DATE`, `SHIP_DATE` -> **Date**
- `SALES`, `PROFIT`, `DISCOUNT` -> **Decimal Number** (or **Fixed decimal number** for currency accuracy)
- `ROW_ID`, `QUANTITY` -> **Whole Number**
- `POSTAL_CODE`, IDs, and text columns -> **Text**
- Do **not** filter out negative `PROFIT` rows or duplicate `ORDER_ID`s. Click **Home -> Close & Apply**.

---

## 3. Recommended DAX Measures & Helper Columns

Create a dedicated `_Measures` table (**Home -> Enter Data -> Name: `_Measures` -> Load**) or place measures on `SALES_CLEAN`.

### Core DAX Measures (Beginner-Friendly)
```dax
Total Sales = SUM(SALES_CLEAN[SALES])
```
```dax
Total Profit = SUM(SALES_CLEAN[PROFIT])
```
```dax
Total Quantity = SUM(SALES_CLEAN[QUANTITY])
```
```dax
Distinct Orders = DISTINCTCOUNT(SALES_CLEAN[ORDER_ID])
```
```dax
Distinct Customers = DISTINCTCOUNT(SALES_CLEAN[CUSTOMER_ID])
```
```dax
Profit Margin % =
DIVIDE([Total Profit], [Total Sales], 0)
```
*(Format `Profit Margin %` as **Percentage** with **2 decimal places** — do not multiply by 100 in DAX when using Percentage formatting.)*

```dax
Average Order Value =
DIVIDE([Total Sales], [Distinct Orders], 0)
```
```dax
Negative Profit Rows =
CALCULATE(
    COUNTROWS(SALES_CLEAN),
    SALES_CLEAN[PROFIT] < 0
)
```

### Calculated Column for Discount-Band Analysis (on `SALES_CLEAN`)
```dax
Discount Band =
SWITCH(
    TRUE(),
    ISBLANK(SALES_CLEAN[DISCOUNT]), "0. Unknown",
    SALES_CLEAN[DISCOUNT] = 0, "1. No Discount (0%)",
    SALES_CLEAN[DISCOUNT] <= 0.20, "2. Low (0% - 20%]",
    SALES_CLEAN[DISCOUNT] <= 0.40, "3. Medium (20% - 40%]",
    "4. High (> 40%)"
)
```
*(Create a matching `Discount Band Sort` integer column `1..4` if you remove the numeric prefixes from labels, and use **Sort by column**.)*

### Optional Date Helper Column (for Slicer)
```dax
Order Year = YEAR(SALES_CLEAN[ORDER_DATE])
```

---

## 4. Dashboard Layout, Visuals & Slicers

### Recommended Page Layout (`16:9` Canvas)
- **Top Banner:** Dashboard title (*Sales Performance & Profitability Dashboard*) + Slicer bar.
- **Row 1 (4 KPI Cards):** `Total Sales`, `Total Profit`, `Distinct Orders`, `Profit Margin %`.
- **Row 2 (Trends & High-Level Splits):**
  - Left (`60%` width): **Line chart** — Monthly Sales & Profit Trend
  - Right (`40%` width): **Clustered bar chart** — Profit by Category (plus Sales by Region)
- **Row 3 (Profitability Drivers):**
  - Left: **Clustered bar chart** — Profit by Sub-Category (highlighting negative bars!)
  - Right: **Clustered column / bar chart** — Segment Comparison & Discount-Band Profitability

### Visual Mapping Table

| Dashboard Element | Visual Type | Axis / Legend | Values (Measures) | Suggested Title |
|---|---|---|---|---|
| **KPI Card 1** | Card | — | `[Total Sales]` | `Total Sales` |
| **KPI Card 2** | Card | — | `[Total Profit]` | `Total Profit` |
| **KPI Card 3** | Card | — | `[Distinct Orders]` | `Distinct Orders` |
| **KPI Card 4** | Card | — | `[Profit Margin %]` | `Profit Margin %` |
| **Monthly Trend** | Line chart | X-axis: `ORDER_DATE` (Year + Month hierarchy, continuous) | Y-axis: `[Total Sales]` (and secondary `[Total Profit]` or dual-page toggle) | `Monthly Sales & Profit Trend (2014–2017)` |
| **Category Profit** | Clustered bar chart | Y-axis: `CATEGORY` | X-axis: `[Total Profit]` (tooltip: `[Total Sales]`, `[Profit Margin %]`) | `Total Profit by Category` |
| **Regional Sales** | Clustered bar chart | Y-axis: `REGION` | X-axis: `[Total Sales]` (tooltip: `[Total Profit]`, `[Profit Margin %]`) | `Total Sales by Region` |
| **Sub-Category Profit** | Clustered bar chart | Y-axis: `SUB_CATEGORY` (sorted by `[Total Profit]` desc) | X-axis: `[Total Profit]` (conditional color: red if `< 0`, teal/blue if `>= 0`) | `Profit by Sub-Category (Loss Areas Highlighted)` |
| **Segment Comparison** | Clustered column chart | X-axis: `SEGMENT` | Y-axis: `[Total Sales]`, `[Total Profit]` (tooltip: `[Distinct Orders]`, `[Profit Margin %]`, `[Average Order Value]`) | `Sales & Profit by Customer Segment` |
| **Discount-Band Profitability** | Line and clustered column chart | X-axis: `Discount Band` | Column: `[Total Profit]`; Line: `[Profit Margin %]` | `Observed Profit & Margin by Discount Band` |

### Slicers & Interactions
- **Slicers (Dropdown or Tile style along the top bar):**
  1. `Order Year` (`2014`, `2015`, `2016`, `2017`)
  2. `Region` (`West`, `East`, `Central`, `South`)
  3. `Category` (`Technology`, `Furniture`, `Office Supplies`)
  4. `Segment` (`Consumer`, `Corporate`, `Home Office`)
- **Recommended Interaction Setting:** Enable **Format -> Edit interactions -> Filter** (instead of Highlight) between bar charts so clicking `Furniture` or `Central` cleanly filters all KPI cards and the monthly trend line.

---

## 5. Formatting & Currency Conventions

- **Currency (`[Total Sales]`, `[Total Profit]`, `[Average Order Value]`):** US Dollar (`$ #,##0.00` on cards/tooltips; `$ #,##0` or `Auto` display units on dense bar labels).
- **Counts (`[Distinct Orders]`, `[Total Quantity]`, `[Negative Profit Rows]`):** Whole number with thousand separator (`#,##0`).
- **Percentages (`[Profit Margin %]`):** `0.00%` (`12.47%`).
- **Negative Profit Visual Cue:** Use **Conditional Formatting** on `Sub-Category` and `Discount Band` bars (`< 0` in muted red e.g. `#D64550`; `>= 0` in blue/slate e.g. `#118DFF`).
- **Wording Discipline:** Title the discount visual *"Observed Profit & Margin by Discount Band"* (avoid claiming discounts *cause* losses).

---

## 6. Validating Power BI KPIs Against Oracle Output

With **no slicers selected**, verify every card and visual in Power BI matches [03_business_analysis_results.txt](file:///C:/SalesPerfprmanceDashboard/sql/03_business_analysis_results.txt):

| Check | Expected Value (from Oracle) |
|---|---|
| `Total Sales` card | **`$2,297,200.86`** |
| `Total Profit` card | **`$286,397.02`** |
| `Distinct Orders` card | **`5,009`** |
| `Profit Margin %` card | **`12.47%`** |
| `Total Quantity` (tooltip/table check) | **`37,873`** |
| `West` Total Sales / Profit | `$725,457.82` / `$108,418.45` |
| `Furniture` Profit / Margin % | `$18,451.27` / `2.49%` |
| `Tables` Profit (Sub-Category bar) | `-$17,725.48` |
| `4. High (> 40%)` Discount Band Profit / Margin | `-$99,558.59` / `-77.40%` |
| Peak Month (`Nov 2017`) Sales | `$118,447.83` |

If any card differs, check:
1. Whether a page/visual filter or slicer is active.
2. Whether `ORDER_ID` used `DISTINCTCOUNT` (not `COUNT` = `9,994`).
3. Whether negative `PROFIT` rows (`1,871` rows) were accidentally filtered out in Power Query.
4. Save the finished report under `C:\SalesPerfprmanceDashboard\powerbi\SalesPerformanceDashboard.pbix`.
