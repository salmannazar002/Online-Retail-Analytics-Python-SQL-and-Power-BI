# Online Retail Analytics: Python, SQL and Power BI

An end-to-end analysis of a UK online gift retailer's transactions (December 2009 to 4 December 2011). This project cleans the data using **Python**, answers business questions using **PostgreSQL**, and presents the results in an interactive 3-page **Power BI** dashboard.

All three tools were reconciled to the same numbers.

## Dashboard Preview


### 1. Sales Overview

![Sales Overview](screenshots/Sales%20Overview.png)

### 2. Product Performance

![Product Performance](screenshots/Product%20Performance.png)

### 3. Customer & Market

![Customer & Market](screenshots/Customer%20%26%20Market%20Analysis.png)

## 1. Business Questions

- How does sales value change month by month, and when are the peaks?
- Which countries and products contribute the most?
- How much of gross sales is lost to returns?
- Who are the repeat customers, and how concentrated is spend?

## 2. Dataset

- **Source:** [Online Retail II – UCI Machine Learning Repository](https://archive.ics.uci.edu/dataset/502/online+retail+ii)
- **Format:** Excel workbook with two worksheets (2009–2010 and 2010–2011).
- **Raw size:** 1,067,371 rows.
- **After cleaning:** 1,014,425 rows.
- **Date range:** 1 December 2009 – 4 December 2011.
- **Countries:** 43.

The raw workbook is not included in this repository. Download it from the source above and place it in `data/`.

## 3. Data Cleaning (Python)

Data preparation was performed using Python and Pandas.

Cleaning decisions:

- Combined both worksheets.
- Removed **34,150 exact duplicate rows**.
- Stored Customer ID as whole numbers and trimmed stray spaces in text fields.
- Created `transaction_value` = Quantity × Price, rounded to 2 decimals.
- Kept returns, missing Customer IDs and adjustment rows in the dataset.
- Applied explicit business rules in SQL and Power BI instead of deleting these records indiscriminately.

**Known data limitation:** The data ends on 4 December 2011. Approximately 18,800 rows from 4–9 December 2011 were lost when the worksheets were combined in Excel because of its row limit. December 2011 is therefore a partial month.

## 4. Metric Definitions

| Metric                 | Definition                                                                                                                           |
| ---------------------- | ------------------------------------------------------------------------------------------------------------------------------------ |
| Sale Line              | Invoice does not start with C or A; quantity and price are positive; stock code is not an excluded non-product code or gift voucher. |
| Gross Sales            | Sum of Quantity × Price on eligible sale lines.                                                                                      |
| Returns Value          | Value of credit lines on C invoices, using the same exclusions, displayed as a positive number.                                      |
| Net Sales              | Gross Sales minus Returns Value.                                                                                                     |
| Return Rate            | Returns Value / Gross Sales.                                                                                                         |
| Sales Invoices         | Distinct invoices with at least one sale line.                                                                                       |
| Identifiable Customers | Distinct Customer IDs on sale lines; blank IDs are excluded.                                                                         |
| Average Order Value    | Gross Sales / Sales Invoices.                                                                                                        |
| Repeat Customers       | Identifiable customers with two or more sales invoices.                                                                              |

Excluded stock codes: POST, DOT, M, BANK CHARGES, ADJUST, ADJUST2, AMAZONFEE, C2, D, S, B, CRUK, TEST001 and TEST002, along with gift vouchers (`gift...`).

Negative quantities on invoices that do not start with C (such as stock write-offs with zero price and no customer ID) are excluded and are not treated as returns.

## 5. Headline Numbers

| Metric                 |          Value |
| ---------------------- | -------------: |
| Gross Sales            | £19,146,281.72 |
| Returns Value          |    £543,661.80 |
| Net Sales              | £18,602,619.92 |
| Return Rate            |          2.84% |
| Sales Invoices         |         38,975 |
| Identifiable Customers |          5,834 |
| Average Order Value    |        £491.25 |
| Units Sold             |     10,936,298 |

These figures match across Python, SQL and Power BI.

| Metric | Python | SQL | Power BI |
|---|---|---|---|
| Rows after cleaning | 1,014,425 | 1,014,425 | 1,014,425 |
| Gross Sales | £19,146,281.72 | (your Q2 total) | £19,146,281.72 |
| Sales Invoices | 38,975 | (Q5a) | 38,975 |
| Identifiable Customers | 5,834 | (Q5a) | 5,834 |

## 6. Key Business Findings

### 1. Sales Depend on the UK

The UK contributes £16.34M, representing 85.3% of gross sales. The other 42 countries contribute 14.7%, but their average order value is £856 compared with £458 in the UK.

**Recommendation:** Protect the UK customer base while developing export accounts, which have higher average order values.

**Limitation:** This analysis uses revenue only; cost and profit data are unavailable.

### 2. Sales Are Seasonal

September to November contributed 36.2% of 2010 gross sales. November 2010 generated £1.43M, while November 2011 generated £1.45M.

**Recommendation:** Plan inventory and cash flow ahead of the autumn sales peak.

**Limitation:** Only two years of data are available, and December 2011 is incomplete.

### 3. A Small Group of Customers Drives Sales

72.0% of identifiable customers placed more than one order (4,198 of 5,834). The top 10% of customers (583 customers) account for 63.5% of identified customer spend.

**Recommendation:** Focus on retaining and rewarding high-value repeat customers.

**Limitation:** 13.0% of gross sales has no Customer ID and cannot be attributed to an individual customer.

### 4. Returns Are Low Overall, With One Large Exception

Returns represent 2.84% of gross sales. January 2011 reached a return rate of 13.7%. The Medium Ceramic Top Storage Jar had a 95% return rate (£77,480 of £81,493), which appears to be associated with one very large cancelled order.

**Recommendation:** Monitor net sales alongside gross sales and investigate unusually large cancellations.

**Limitation:** Return reasons are not recorded in the dataset.

### 5. Sales Are Spread Across a Long Tail of Products

The top 10 products contribute only 7.6% of gross sales. Regency Cakestand 3 Tier leads with approximately £325K in sales.

**Recommendation:** Manage product performance across the wider product range rather than focusing only on a few top-selling products.

**Limitation:** Product descriptions vary, so grouping products by StockCode is more reliable.

## 7. Dashboard Pages

The Power BI dashboard contains three interactive pages.

1. **Sales Overview:** KPI cards, monthly gross sales trend and top 10 countries.
2. **Product Performance:** Top 10 products by sales and units, plus product-level return analysis.
3. **Customer & Market:** Customer order bands, top 10 customers by spend and country comparison.

## 8. Tools & Technologies

- **Python:** Pandas, NumPy and Matplotlib for data cleaning and exploratory analysis.
- **PostgreSQL:** SQL aggregations, CTEs, window functions and business analysis.
- **Power BI:** DAX measures, data modelling, interactive slicers and dashboard development.
- **GitHub:** Project documentation and version control.

## 9. SQL Techniques Used

- Aggregations with `FILTER`.
- Common Table Expressions (CTEs).
- Window functions: `RANK()` and `ROW_NUMBER()`.
- `PARTITION BY` for ranking the top three products per month.
- Conditional logic using `CASE`.

## 10. Project Structure

```text
online-retail-analytics/
├── README.md
├── data/
│   └── README.md        (where to download the raw workbook)
├── python/
│   └── online sales data.ipynb
├── sql/
│   └── online Retail analysis project.sql
├── powerbi/
│   └── Online_Retail_Analysis_Dashboard.pbix
└── screenshots/
    ├── Sales Overview.png
    ├── Product Performance.png
    └── Customer & Market Analysis.png
```

## 11. How to Reproduce

1. Download the Online Retail II dataset and place the workbook in the `data/` folder.
2. Run the Python notebook to clean and combine the worksheets and create `cleaned_online_retail.csv`.
3. Create the PostgreSQL table using the SQL setup script, load the cleaned CSV, and execute the analysis queries.
4. Open the Power BI dashboard in Power BI Desktop and connect it to the same cleaned dataset.

## 12. Limitations

- The dataset ends on 4 December 2011, making December 2011 a partial month.
- Approximately 18,800 rows were lost during Excel worksheet combination because of the row limit.
- Cost and margin data are unavailable, so profitability cannot be calculated.
- 13.0% of gross sales has no Customer ID and cannot be included in customer-level analysis.
- Return reasons are not recorded.
- Historical findings may not represent current retail behaviour.

## 13. About

## 13. About

**Salmaan Nazar**, Aspiring Data Analyst

LinkedIn: [linkedin.com/in/salmaannazar](https://www.linkedin.com/in/salmaannazar/)
