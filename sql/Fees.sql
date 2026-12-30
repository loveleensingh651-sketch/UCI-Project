USE uci_retail;

-- C. Revenue leakage. How much is lost to returns, cancellations and fees, and 
-- where do they concentrate?

-- how much is total fees including charges which were not given by company (i.e. costumers) 
SELECT ROUND(SUM(UnitPrice*Quantity),2) AS total_fees
FROM fees;
-- So, total_cost is -23522.64

-- total revenue from transaction tabel 
SELECT 
    FORMAT(SUM(UnitPrice * Quantity),2) AS revenue_transaction_table
FROM
    transactions;



-- various non-products and their share in this cost.
SELECT 
	StockCode, 
	Description,
    ROUND(SUM(CASE WHEN InvoiceStatus != "Done" THEN UnitPrice*Quantity END),2) AS total_cost,
    ROUND(SUM(CASE WHEN InvoiceStatus = "Done" THEN UnitPrice*Quantity END),2) AS total_returned,
    ROUND(SUM(UnitPrice*Quantity),2) AS total
FROM fees
GROUP BY StockCode, Description
ORDER BY total;


-- Country wise fees
SELECT 
	Country, 
	ABS(ROUND(SUM(UnitPrice*Quantity),2)) AS total_cost,
    ROUND(SUM(UnitPrice*Quantity)/SUM(SUM(UnitPrice*Quantity)) OVER() *100,3) AS percentage_of_all
FROM fees
WHERE InvoiceStatus = "Returned"
GROUP BY Country
ORDER BY total_cost DESC
;










