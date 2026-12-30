USE uci_retail;

-- B. Products and seasonality. Which products and months drive revenue, and
--  what does the long tail look like?

-- Total Orders
SELECT COUNT(DISTINCT InvoiceNo) AS total_orders
FROM transactions;


-- 1. Average Order Values(AOV)
SELECT 
    ROUND(SUM(UnitPrice * Quantity)/COUNT(DISTINCT InvoiceNo),2) AS average_order_value
FROM
    transactions;


-- 2. Product-wise Revenue
SELECT 
	p.Description, 
	FORMAT(SUM(UnitPrice*Quantity),2) AS total_revenue
FROM products p
JOIN transactions t
ON p.StockCode = t.StockCode 
GROUP BY p.Description
ORDER BY total_revenue DESC;


-- 3. Products by Country
WITH rnk AS (
	SELECT
		ROW_NUMBER() OVER(PARTITION BY Country ORDER BY SUM(UnitPrice*Quantity) DESC) AS ranking,
		t.Country,
		p.Description, 
		ROUND(SUM(UnitPrice*Quantity),2) AS total_revenue,
        ROUND(SUM(UnitPrice*Quantity)/COUNT(DISTINCT InvoiceNo),2) AS avg_revenue_per_order
	FROM transactions t
	LEFT JOIN Products p
	ON t.StockCode = p.StockCode
	GROUP BY t.Country, p.Description 
)
SELECT *
FROM rnk
WHERE ranking<=3;


-- 4. Monthly Trend
SELECT Year,
	MonthName,
    FORMAT(SUM(UnitPrice*Quantity),2) AS Total_revenue
    FROM dates d
    JOIN transactions t
    ON d.InvoiceDateKey = t.InvoiceDateKey
GROUP BY Year,MonthName;


--  5. Monthly New vs Returning 
-- i saw only this hint to use cte to compare register date with window function
WITH cust AS (
	SELECT 
    InvoiceNo,
    CustomerID, 
    InvoiceDateKey AS today_date,
    DATE_FORMAT(MIN(InvoiceDateKey) OVER(partition by CustomerID),'%Y-%m') AS registered_date
    FROM transactions 
    WHERE CustomerID IS NOT NULL AND InvoiceStatus != "Returned"
    GROUP BY InvoiceNo, CustomerID, InvoiceDateKey
),
labels AS (
	SELECT *, 
		CASE WHEN registered_date = DATE_FORMAT(today_date,'%Y-%m') THEN "New"
			WHEN registered_date < DATE_FORMAT(today_date,'%Y-%m') THEN "Returning"
            END AS customer_type
		FROM cust
)
SELECT
	Year, 
    MonthNo,
	MonthName,
    COUNT(DISTINCT CASE WHEN customer_type = 'New' THEN customerID END) AS new_customers,
    COUNT(DISTINCT CASE WHEN customer_type = 'Returning' THEN customerID END) AS returning_customers
FROM labels c
JOIN dates d
ON c.today_date = d.InvoiceDateKey
GROUP BY Year, MonthNo, MonthName;