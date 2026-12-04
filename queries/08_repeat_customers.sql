-- What share of customers bought in more than one year (retention)?
WITH cust_years AS (
  SELECT CustomerId, COUNT(DISTINCT strftime('%Y', InvoiceDate)) AS active_years FROM Invoice GROUP BY CustomerId)
SELECT active_years, COUNT(*) AS customers,
  ROUND(100.0*COUNT(*)/(SELECT COUNT(*) FROM cust_years),1) AS pct
FROM cust_years GROUP BY active_years ORDER BY active_years;
