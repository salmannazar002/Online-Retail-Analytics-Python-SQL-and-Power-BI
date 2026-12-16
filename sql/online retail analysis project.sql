
-- 00_create_table.sql   (PostgreSQL)
-- Creates the table used by all other .sql files.
-- Source data: cleaned_online_retail_2.csv
-- Both worksheets combined, 1 Dec 2009 - 4 Dec 2011, 1,014,425 rows
-- (34,150 exact duplicate rows removed; data ends 4 Dec 2011 because of Excel's row limit)
-----------------------------------------------------------------------------------------------------------------------

CREATE TABLE public.online_retail (
    "Invoice" VARCHAR(20),
    "StockCode" VARCHAR(20),
    "Description" TEXT,
    "Quantity" INTEGER,
    "InvoiceDate" TIMESTAMP,
    "Price" NUMERIC(12,2),
    "Customer ID" NUMERIC(10,0),
    "Country" VARCHAR(100),
    transaction_value NUMERIC(14,2)
);
SELECT * FROM public.online_retail
LIMIT 10 ;

--Q1.Checking the data is loaded correctly
----------------------------------------

-- 1.1 Total rows 
-----------------
SELECT count(*) FROM public.online_retail;

-- 1.2 Date range
-----------------
SELECT min("InvoiceDate"),max("InvoiceDate") FROM public.online_retail;

-- 1.3 Missing customer IDs
---------------------------
SELECT count(*) FROM public.online_retail WHERE "Customer ID" IS NULL;

-- 1.4 Negative quantities
--------------------------
SELECT count( * ) FROM public.online_retail WHERE "Quantity"<0;

-- 1.5 Negative prices
----------------------
SELECT count( * ) FROM public.online_retail WHERE "Price" <0;

-- 1.6 Duplicate rows (all rows minus unique rows = extra copies)
-----------------------------------------------------------------
SELECT (SELECT count( * ) FROM online_retail) - (SELECT count (*) FROM (SELECT DISTINCT * FROM online_retail)s) AS duplicate_rows;

-- Q2:sales_analysis.sql   (PostgreSQL)   Table: public.online_retail (Q2-Q7)
---------------------------------------------------------------------------------------------------------------------------

-- Q2. Monthly trend of sales value
-----------------------------------
SELECT DATE_TRUNC('month', "InvoiceDate")::date AS MONTH,
       ROUND(SUM("Quantity" * "Price"), 2)       AS sales_value
FROM public.online_retail
WHERE "Invoice" NOT LIKE 'C%'
  AND "Quantity" > 0
  AND "Price" > 0
    AND "StockCode" NOT IN ('POST','DOT','M','BANK CHARGES','ADJUST','ADJUST2',
                          'AMAZONFEE','C2','D','S','B','CRUK','TEST001','TEST002')
  AND "StockCode" NOT LIKE 'gift%'
GROUP BY 1
ORDER BY 1;

--Q3a. Top 10 products by value
-----------------------------
SELECT "StockCode",max("Description") AS description,
round(sum("Quantity" * "Price"),2) AS total_value,
sum("Quantity") AS total_unit 
FROM online_retail 
WHERE "Invoice" NOT LIKE 'C%'
AND "Quantity">0
AND "Price">0
AND "StockCode" NOT IN ('POST','DOT','M','BANK CHARGES','ADJUST','ADJUST2',
                          'AMAZONFEE','C2','D','S','B','CRUK','TEST001','TEST002')
AND "StockCode" NOT LIKE 'gift%'
GROUP BY "StockCode"
ORDER BY total_value DESC
LIMIT 10;

-- Q3b. Top 10 products by quantity
-----------------------------------
SELECT "StockCode",max("Description"),
round(sum("Quantity"* "Price"),2) AS total_value,
sum("Quantity") AS total_units
FROM online_retail
WHERE "Invoice" NOT LIKE 'C%'
AND "Quantity">0
AND "Price">0
AND "StockCode" NOT IN ('POST','DOT','M','BANK CHARGES','ADJUST','ADJUST2',
                          'AMAZONFEE','C2','D','S','B','CRUK','TEST001','TEST002')
AND "StockCode" NOT LIKE 'gift%'
GROUP BY "StockCode"
ORDER BY total_units DESC
LIMIT 10;

-- Q4. Country contribution, share of total and rank (window functions)
-----------------------------------------------------------------------
SELECT  "Country",
round(sum("Quantity" * "Price"),2) AS total_value
FROM online_retail
WHERE "Invoice" NOT LIKE 'C%'
AND "Quantity">0
AND "Price" >0
AND "StockCode" NOT IN ('POST','DOT','M','BANK CHARGES','ADJUST','ADJUST2',
                          'AMAZONFEE','C2','D','S','B','CRUK','TEST001','TEST002') 
AND "StockCode" NOT LIKE 'gift%'
GROUP BY "Country"
ORDER BY total_value DESC;

SELECT RANK() OVER (ORDER BY SUM("Quantity" * "Price") DESC)  AS sales_rank,
       "Country",
       ROUND(SUM("Quantity" * "Price"), 2)                    AS total_value,
       ROUND(100.0 * SUM("Quantity" * "Price")
             / SUM(SUM("Quantity" * "Price")) OVER (), 1)     AS pct_of_total,
       COUNT(DISTINCT "Invoice")                              AS invoices
FROM public.online_retail
WHERE "Invoice" NOT LIKE 'C%'
  AND "Quantity" > 0
  AND "Price" > 0
  AND "StockCode" NOT IN ('POST','DOT','M','BANK CHARGES','ADJUST','ADJUST2',
                          'AMAZONFEE','C2','D','S','B','CRUK','TEST001','TEST002')
  AND "StockCode" NOT LIKE 'gift%'
GROUP BY "Country"
ORDER BY sales_rank;

-- Q5a. Distinct sales invoices and identifiable customers
-----------------------------------------------------------
SELECT count (DISTINCT "Invoice") AS sales_invoices,
       count (DISTINCT "Customer ID") AS identifiable_customers
       FROM online_retail
       WHERE "Invoice" NOT LIKE 'C%'
       AND "StockCode" NOT LIKE 'gift%'
       AND "Quantity">0
       AND "Price">0
       AND "StockCode" NOT IN ('POST','DOT','M','BANK CHARGES','ADJUST','ADJUST2',
                          'AMAZONFEE','C2','D','S','B','CRUK','TEST001','TEST002');

-- - Q5b. Sales invoices with no customer ID
------------------------------------------
SELECT count (DISTINCT "Invoice") AS invoices_without_customer
FROM online_retail
WHERE "Invoice" NOT LIKE 'C%'
AND "Quantity">0
AND "Price">0
AND "StockCode" NOT LIKE 'gift%'
AND "Customer ID" IS NULL 
AND "StockCode" NOT IN ('POST','DOT','M','BANK CHARGES','ADJUST','ADJUST2',
                          'AMAZONFEE','C2','D','S','B','CRUK','TEST001','TEST002');

-- Q6. Average order value (CTE: one row per invoice first, then average)
-------------------------------------------------------------------------
WITH total_orders AS (
SELECT "Invoice",sum("Quantity" * "Price") AS order_value
FROM online_retail
WHERE "Invoice" NOT LIKE 'C%'
AND "Quantity" >0
AND "Price" >0
AND "StockCode" NOT LIKE 'gift%'
AND "StockCode" NOT IN('POST','DOT','M','BANK CHARGES','ADJUST','ADJUST2',
                              'AMAZONFEE','C2','D','S','B','CRUK','TEST001','TEST002')
GROUP BY "Invoice")
SELECT count (*) AS total_order,
round(sum(order_value),2) AS total_sales,
round(avg(order_value),2) AS mean_sales_value
FROM total_orders;

-- Q7a. Returns by month
--------------------------
SELECT DATE_TRUNC('MONTH', "InvoiceDate")::date AS MONTH,
       ROUND(SUM("Quantity" * "Price")
             FILTER (WHERE "Invoice" NOT LIKE 'C%' AND "Quantity" > 0 AND "Price" > 0), 2) AS gross_sales,
       ROUND(-SUM("Quantity" * "Price")
             FILTER (WHERE "Invoice" LIKE 'C%'), 2)                                        AS returns_value,
       ROUND(100.0 * -SUM("Quantity" * "Price") FILTER (WHERE "Invoice" LIKE 'C%')
             / SUM("Quantity" * "Price")
               FILTER (WHERE "Invoice" NOT LIKE 'C%' AND "Quantity" > 0 AND "Price" > 0), 1) AS return_rate_pct,
       COUNT(DISTINCT "Invoice") FILTER (WHERE "Invoice" LIKE 'C%')                         AS cancel_invoices
FROM public.online_retail
WHERE "StockCode" NOT IN ('POST','DOT','M','BANK CHARGES','ADJUST','ADJUST2',
                          'AMAZONFEE','C2','D','S','B','CRUK','TEST001','TEST002')
  AND "StockCode" NOT LIKE 'gift%'
GROUP BY 1
ORDER BY 1;

-- Q7b. Returns by country (top 5 by value)
-------------------------------------------
SELECT "Country",
       ROUND(-SUM("Quantity" * "Price") FILTER (WHERE "Invoice" LIKE 'C%'), 2) AS returns_value,
       ROUND(100.0 * -SUM("Quantity" * "Price") FILTER (WHERE "Invoice" LIKE 'C%')
             / SUM("Quantity" * "Price")
               FILTER (WHERE "Invoice" NOT LIKE 'C%' AND "Quantity" > 0 AND "Price" > 0), 1) AS return_rate_pct
FROM public.online_retail
WHERE "StockCode" NOT IN ('POST','DOT','M','BANK CHARGES','ADJUST','ADJUST2',
                          'AMAZONFEE','C2','D','S','B','CRUK','TEST001','TEST002')
  AND "StockCode" NOT LIKE 'gift%'
GROUP BY "Country"
HAVING SUM("Quantity" * "Price") FILTER (WHERE "Invoice" LIKE 'C%') IS NOT NULL
ORDER BY returns_value DESC
LIMIT 5;

--Q3.customer and product analysis (Q8 & Q9)
--------------------------------------------------------------------------------------------------------------------------

-- Q8. CTE: spend per customer first, then summarised by order band
-- (also answers repeat-customer analysis)
---------------------------------------------------------------------------

WITH customer_summary AS (
SELECT "Customer ID" AS customer_id,
count( DISTINCT "Invoice") AS orders,
sum("Quantity" * "Price") AS total_spend
FROM online_retail
WHERE "Customer ID" IS NOT NULL
AND "Quantity">0
AND "Price">0
AND "Invoice" NOT LIKE 'C%'
AND "StockCode" NOT LIKE 'gift%'
AND "StockCode" NOT IN ('POST','DOT','M','BANK CHARGES','ADJUST','ADJUST2',
          'AMAZONFEE','C2','D','S','B','CRUK','TEST001','TEST002') 
GROUP BY "Customer ID")

SELECT 
    CASE
        WHEN orders=1 THEN '1 order'
        WHEN orders BETWEEN 2 AND 4 THEN '2-4 order'
        WHEN orders BETWEEN 5 AND 10  THEN '5-10 order'
        ELSE '11+ order'
    END AS order_details,
    count( * )  AS customers,
    round (sum(total_spend),2) AS total_spend
FROM customer_summary
GROUP BY 1 
ORDER BY MIN(orders);

--Q9a. sales per product per month
-----------------------------------
SELECT DATE_TRUNC('MONTH',"InvoiceDate"):: DATE AS sales_month,"StockCode",
       MAX("Description") AS product_name,
       sum("Quantity" * "Price") AS sales_value
       FROM online_retail
       WHERE "Quantity">0
       AND "Price">0
       AND "Invoice" NOT LIKE 'C%'
       AND "StockCode" NOT LIKE 'gift%'
       AND "StockCode" NOT IN ('POST','DOT','M','BANK CHARGES','ADJUST','ADJUST2',
        'AMAZONFEE','C2','D','S','B','CRUK','TEST001','TEST002')
        GROUP BY 1,"StockCode";

-- Q9b. Window function: top 3 products by sales value within each month
--------------------------------------------------------------------------
WITH product_month AS (
    SELECT
        DATE_TRUNC('month', "InvoiceDate")::DATE AS sales_month,
        "StockCode",
        MAX("Description")                       AS product_name,
        SUM("Quantity" * "Price")                AS product_sales
    FROM online_retail
    WHERE "Quantity" > 0
      AND "Price" > 0
      AND "Invoice" NOT LIKE 'C%'
      AND "StockCode" NOT LIKE 'gift%'
      AND "StockCode" NOT IN ('POST','DOT','M','BANK CHARGES','ADJUST','ADJUST2',
            'AMAZONFEE','C2','D','S','B','CRUK','TEST001','TEST002')
    GROUP BY 1, "StockCode"
),
ranked AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY sales_month
            ORDER BY product_sales DESC
        ) AS rank_in_month
    FROM product_month
)
SELECT
    sales_month,
    rank_in_month,
    "StockCode",
    product_name,
    ROUND(product_sales, 2) AS product_sales
FROM ranked
WHERE rank_in_month <= 3
ORDER BY sales_month, rank_in_month;
   
-- Q9c. Window function: rank customers by spend (top 10)   
---------------------------------------------------   
SELECT
    "Customer ID" AS customer_id,
    COUNT(DISTINCT "Invoice")                          AS orders,
    ROUND(SUM("Quantity" * "Price"), 2)                AS total_spend,
    RANK() OVER (ORDER BY SUM("Quantity" * "Price") DESC) AS spend_rank
FROM online_retail
WHERE "Customer ID" IS NOT NULL
  AND "Quantity" > 0
  AND "Price" > 0
  AND "Invoice" NOT LIKE 'C%'
  AND "StockCode" NOT LIKE 'gift%'
  AND "StockCode" NOT IN ('POST','DOT','M','BANK CHARGES','ADJUST','ADJUST2',
        'AMAZONFEE','C2','D','S','B','CRUK','TEST001','TEST002')
GROUP BY "Customer ID"
ORDER BY spend_rank
LIMIT 10;