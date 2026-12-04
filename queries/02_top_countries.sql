-- Which countries bring the most revenue and what share of the total?
SELECT BillingCountry AS country, COUNT(*) AS invoices, ROUND(SUM(Total),2) AS revenue,
  ROUND(100.0*SUM(Total)/(SELECT SUM(Total) FROM Invoice),1) AS pct_of_total
FROM Invoice GROUP BY country ORDER BY revenue DESC LIMIT 5;
