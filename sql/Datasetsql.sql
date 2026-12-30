
USE uci_retail;

-- SHOW CREATE TABLE products;

-- ALTER TABLE transactions MODIFY TransactionID BIGINT PRIMARY KEY;ALTER TABLE products MODIFY StockCode VARCHAR(20) PRIMARY KEY;

-- ALTER TABLE Dates MODIFY InvoiceDateKey DATETIME PRIMARY KEY;

-- -- Adding foreign keys

-- -- StockCode foreign key
-- ALTER TABLE transactions MODIFY StockCode VARCHAR(20);

-- ALTER TABLE  transactions ADD CONSTRAINT fk_transaction_stockcode
-- FOREIGN KEY (StockCode) REFERENCES products(StockCode);

-- -- Date key
-- ALTER TABLE dates MODIFY InvoiceDateKey DATE ;

-- ALTER TABLE transactions ADD CONSTRAINT fk_transaction_invoicedatekey
-- FOREIGN KEY (InvoiceDateKey) REFERENCES dates(InvoiceDateKey);

-- -- RENAME TABLE td TO transactions;

-- ALTER TABLE fees MODIFY TransactionID BIGINT PRIMARY KEY;

SELECT *
FROM transactions;

SELECT *
FROM dates;

SELECT *
FROM products;

SELECT *
FROM fees;

SELECT COUNT(*)
FROM transactions;

SELECT COUNT(*)
FROM dates;

SELECT COUNT(*)
FROM products;

SELECT COUNT(*)
FROM fees;


-- Customers with more than one country
SELECT customerID
FROM (
	SELECT customerID, Country
	FROM transactions
	GROUP BY customerID, Country
	ORDER BY customerID
    ) t
GROUP BY customerID
HAVING count(customerID)>1;

