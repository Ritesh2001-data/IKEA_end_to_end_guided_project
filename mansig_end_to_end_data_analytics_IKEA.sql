
ALTER TABLE gold.online_retail
ALTER COLUMN invoice_date TYPE TIMESTAMP
USING TO_TIMESTAMP(invoice_date, 'DD-MM-YYYY HH24:MI');
SELECT 
    COUNT(*) FILTER (WHERE invoice_date >= '2009-12-01' AND invoice_date < '2010-12-01') AS rows_2009_2010,
    COUNT(*) FILTER (WHERE invoice_date >= '2010-12-01' AND invoice_date <= '2011-12-31') AS rows_2010_2011,
    COUNT(*) AS total_rows
FROM online_retail;

 
-- CONVERT TYPES SAFELY
SELECT 
    invoice AS "Invoice", 
    stock_code AS "StockCode", 
    description AS "Description", 
    quantity AS "Quantity",
    CASE 
        WHEN invoice_date::text ~ '^\d{4}-\d{2}-\d{2}' 
            THEN TO_TIMESTAMP(invoice_date::text, 'YYYY-MM-DD HH24:MI:SS')
        WHEN invoice_date::text ~ '^\d{2}-\d{2}-\d{4}' 
            THEN TO_TIMESTAMP(invoice_date::text, 'DD-MM-YYYY HH24:MI:SS')
        ELSE NULL 
    END AS "InvoiceDate",
    CASE 
        WHEN price::text ~ '^-?\d+(\.\d+)?$' 
            THEN price::numeric(10,2)
        ELSE NULL 
    END AS "Price",
    customer_id AS "Customer_ID", 
    country AS "Country",
    CASE 
        WHEN invoice_date::date <= '2010-12-09' THEN '2009-2010'
        ELSE '2010-2011'
    END AS "SourceSheet"
FROM gold.online_retail;

SELECT 
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (WHERE invoice_date IS NULL) AS failed_dates,
    COUNT(*) FILTER (WHERE price IS NULL) AS failed_prices
FROM gold.online_retail;

-- check missing customer ID
SELECT count(*) as missing_customer_id
FROM
gold.online_retail
WHERE customer_id is NULL

-- check negative or zero quantity
select count(*) as negative_qty
from gold.online_retail
where quantity <= 0

-- missing description
SELECT count(*) as missing_description
from gold.online_retail
where description is null

-- exact duplicate rows
select invoice, stock_code, description, quantity, Invoice_Date, Price, Customer_ID, Country,
count(*) as exactdupecount
from gold.online_retail
group by invoice, stock_code, description, quantity, Invoice_Date, Price, Customer_ID, Country
having count(*) > 1

