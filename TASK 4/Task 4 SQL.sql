-- 1) All UK rows on 2010-12-01
SELECT *
FROM Transactions
WHERE Country = 'United Kingdom'
  AND DATE(InvoiceDate) = '2010-12-01'
LIMIT 1363;  -- optional: keep to first 1363 rows

-- 2) Expensive items (> 10.00)
SELECT InvoiceNo, StockCode, Description, Quantity, UnitPrice, InvoiceDate
FROM Transactions
WHERE UnitPrice > 10.00
ORDER BY UnitPrice DESC;

-- 7) Invoice-level totals
SELECT
  InvoiceNo,
  MIN(InvoiceDate) AS InvoiceTime,
  SUM(Quantity) AS TotalItems,
  ROUND(SUM(Quantity * UnitPrice), 2) AS InvoiceRevenue
FROM Transactions
GROUP BY InvoiceNo
ORDER BY InvoiceRevenue DESC;

-- INNER JOIN
SELECT 
    t.InvoiceNo,
    t.CustomerID,
    c.CustomerName,
    t.Country,
    t.UnitPrice
FROM Transactions t
INNER JOIN Customers c
    ON t.CustomerID = c.CustomerID
LIMIT 10;
-- LEFT JOIN

SELECT 
    t.InvoiceNo,
    t.CustomerID,
    c.CustomerName,
    c.Segment
FROM Transactions t
LEFT JOIN Customers c
    ON t.CustomerID = c.CustomerID
LIMIT 10;

-- RIGHT JOIN
SELECT 
    t.InvoiceNo,
    t.CustomerID,
    c.CustomerName,
    c.Segment
FROM Transactions t
RIGHT JOIN Customers c
    ON t.CustomerID = c.CustomerID;

-- aggregate function SUM

SELECT SUM(Quantity) AS TotalQuantity
FROM Transactions;
-- aggregate function AVG
SELECT AVG(Quantity) AS AvgQuantity
FROM Transactions;


-- SUBQUERY
SELECT DISTINCT StockCode, Description, UnitPrice
FROM Transactions t
WHERE UnitPrice > (SELECT AVG(UnitPrice) FROM Transactions);

SELECT CustomerID
FROM Transactions
WHERE CustomerID IS NOT NULL
GROUP BY CustomerID
HAVING COUNT(DISTINCT InvoiceNo) = 1;




-- 1) Detail-level view for analysis
CREATE OR REPLACE VIEW v_transactions_enriched AS
SELECT
    InvoiceNo,
    StockCode,
    Description,
    Quantity,
    UnitPrice,
    CustomerID,
    Country,
    InvoiceDate,
    DATE(InvoiceDate)                  AS invoice_date,
    YEAR(InvoiceDate)                  AS year_num,
    MONTH(InvoiceDate)                 AS month_num,
    DAY(InvoiceDate)                   AS day_num,
    HOUR(InvoiceDate)                  AS hour_num,
    DAYNAME(InvoiceDate)               AS weekday_name,
    WEEKOFYEAR(InvoiceDate)            AS week_of_year,
    (Quantity * UnitPrice)             AS line_revenue,
    CASE 
        WHEN Quantity < 0 OR InvoiceNo LIKE 'C%' THEN 1
        ELSE 0
    END                                AS is_return
FROM Transactions;
--QUERIES WITH INDEXES

-- 1) Fast lookups by invoice (view all lines in an invoice)
CREATE INDEX idx_trx_invoice ON Transactions (InvoiceNo);

-- 2) Date-range analytics per customer (equality + range order)
CREATE INDEX idx_trx_customer_date ON Transactions (CustomerID, InvoiceDate);

-- 3) Global date-range scans (dashboards, daily sales, etc.)
CREATE INDEX idx_trx_date ON Transactions (InvoiceDate);

-- 4) Product lookups / product analytics
CREATE INDEX idx_trx_stock ON Transactions (StockCode);

-- 5) Country + time (geo filters on reports)
CREATE INDEX idx_trx_country_date ON Transactions (Country, InvoiceDate);


