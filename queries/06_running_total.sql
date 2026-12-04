-- What is the cumulative revenue by month in the last year of data?
WITH monthly AS (
  SELECT strftime('%Y-%m', InvoiceDate) AS month, SUM(Total) AS revenue
  FROM Invoice WHERE InvoiceDate >= '2025-01-01' GROUP BY month)
SELECT month, ROUND(revenue,2) AS revenue,
  ROUND(SUM(revenue) OVER (ORDER BY month),2) AS cumulative
FROM monthly ORDER BY month;
