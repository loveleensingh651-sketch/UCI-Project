USE uci_retail;

-- Problem Statement
-- A. Customer value and retention. Which customers drive revenue, and how many come back? This leads to RFM segments and cohorts.



-- 1. TOP 10 Customers with most total_order_quantity
SELECT CustomerID, SUM(Quantity) AS total_quantity
,SUM(Quantity)/SUM(SUM(Quantity)) OVER() *100 AS percentage
FROM transactions
WHERE CustomerID IS NOT NULL
GROUP BY CustomerID
ORDER BY total_quantity DESC
LIMIT 10;
-- customerID 14646 has most most order_quantity and has ~2.5 times more than 2nd customer


-- 2. Customers with one vs more than one orders
WITH types AS (
	SELECT
		CustomerID,
		CASE WHEN COUNT(DISTINCT InvoiceNo) = 1 THEN "one_time_buyer" 
			WHEN COUNT(DISTINCT InvoiceNo) > 1 THEN "multiple_time_buyer"
			END AS customerType
		FROM transactions
		WHERE CustomerID IS NOT NULL
		GROUP BY CustomerID
	)
SELECT 
	CustomerType,
	COUNT(CustomerType) AS total_customers,
	ROUND(COUNT(CustomerType)/SUM(COUNT(*)) OVER() *100,2) AS percentage,
    SUM(COUNT(customerType)) OVER() AS total
FROM types
GROUP BY CustomerType;
-- there are 30.45% one time customers  out of 4361 !!

-- 3. geographical customers distribution
SELECT 
	Country, 
	COUNT(DISTINCT customerID) AS totalCustomers,
    ROUND(COUNT(DISTINCT customerID)/SUM(COUNT(DISTINCT customerID)) OVER() *100,2) AS "%_of_totalCustomers",
	ROUND(SUM(unitPrice*Quantity),2) AS revenue,
    ROUND(SUM(unitPrice*Quantity)/(SELECT SUM(Quantity*UnitPrice) FROM transactions)*100,2) AS "%_of_totalRevenue",
    ROUND(AVG(UnitPrice*Quantity),2) AS average
FROM transactions
GROUP BY Country
ORDER BY totalCustomers DESC;
-- UK contributes most totalCustomers(90.20%) and revenue(84.75) 
-- most of countries have correlated revenue and totalCustomers
-- 		except Netherlands(Customers(0.21) and revenue(2.9)), Eire Where less customers are producing more revenue


-- 4. total revenue of return and purchases products
SELECT 
	InvoiceStatus, 
	FORMAT(SUM(Quantity),0) AS total_quantity,
    FORMAT(SUM(Quantity*UnitPrice),2) AS total_revenue
FROM transactions
GROUP BY InvoiceStatus WITH ROLLUP;
-- Return products are 2.15% and revenue deducted 2.32%
-- total quantity 5,291,433 and revenue 9,772,003 (after deductions)


-- 5. to find top N customers basis of RFM (Recency, Frequency, Monetary value)
WITH rnk AS (
	SELECT
		customerID, 
		ROUND(SUM(UnitPrice*Quantity),2) AS revenue,
        ROUND(COUNT(DISTINCT InvoiceNo),2) AS total_orders,
        MAX(InvoiceDateKey) AS recent_purchase_date,
        DATEDIFF((SELECT MAX(InvoiceDateKey) FROM transactions),MAX(InvoiceDateKey)) AS date_diff 
	FROM transactions
	GROUP BY customerID
    ),
percent AS(
	SELECT *, 
		ROUND(revenue/SUM(revenue) OVER()*100, 2) AS percent_of_total_revenue,
        ROUND(total_orders/SUM(total_orders) OVER()*100,2) AS percent_of_total_orders		
        FROM rnk
)
SELECT 
	dense_rank() OVER(ORDER BY revenue DESC, total_orders DESC, date_diff ASC) AS ranking,
    customerID,
    revenue,
	percent_of_total_revenue,
    total_orders,
    percent_of_total_orders,
    recent_purchase_date,
    date_diff
FROM percent
WHERE CustomerID IS NOT NULL
ORDER BY ranking
LIMIT 10 ;
-- 14646 contributes most revenue, total_quantity and recent_purcase date was only 1 day ago 
-- 14911 contributes good revenue , total_order but last order was 24 days ago - need to investigate


--  6. RFM segments
WITH total AS (
	SELECT
		customerID, 
		ROUND(SUM(UnitPrice*Quantity),2) AS revenue,
        ROUND(COUNT(DISTINCT InvoiceNo),2) AS total_orders,
        MAX(InvoiceDateKey) AS recent_purchase_date,
        DATEDIFF((SELECT MAX(InvoiceDateKey) FROM transactions),MAX(InvoiceDateKey)) AS date_diff 
	FROM transactions
    WHERE InvoiceStatus != 'Returned'
	GROUP BY customerID
    ),
rfm AS (
	SELECT 
		customerID,
		revenue,
		total_orders,
		recent_purchase_date,
		date_diff,
		NTILE(5) OVER(ORDER BY date_diff DESC) AS r_score,
		NTILE(5) OVER(ORDER BY total_orders ASC) AS f_score,
		NTILE(5) OVER(ORDER BY revenue ASC) AS m_score
	FROM total
	WHERE CustomerID IS NOT NULL
),
rfm_segment AS ( -- i searched these segments of rfm
	SELECT 
		*,
		CASE WHEN r_score = 5 AND f_score = 5 AND m_score = 5 THEN '1. Champions'
			WHEN r_score = 1 AND f_score = 1 AND m_score = 1 THEN '7. Not Interested'
            WHEN r_score = 5 AND f_score <= 2 AND m_score <= 3 THEN '4. New Customers'
			WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4 THEN '2. Loyalists'
            WHEN r_score >= 4 AND f_score >= 3 AND m_score >= 3 THEN '3. Potential Loyalists'
            WHEN r_score = 5 AND f_score <= 2 AND m_score >=4 THEN '5. New Premium Customers'
            WHEN r_score <=3 AND f_score >= 4 AND m_score >= 4 THEN '6. At Risk'
            WHEN r_score = 1 AND (f_score >=3 OR m_score >= 3) THEN '8. Need Attention'
            WHEN r_score <= 2 AND f_score <=2 AND m_score <= 2 THEN '9. Lost'
            ELSE 'Normal Buyers'
		END AS rfm_segments
	FROM rfm
)
SELECT 
	rfm_segments,
    COUNT(rfm_segments) AS total_customers,
    ROUND(COUNT(rfm_segments)/SUM(COUNT(rfm_segments)) OVER() *100,2) AS total_percentage
FROM rfm_segment
GROUP BY rfm_segments
ORDER BY rfm_segments
;



