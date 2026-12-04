-- How much revenue per year, and how fast is it growing?
WITH yearly AS (
  SELECT strftime('%Y', InvoiceDate) AS year, ROUND(SUM(Total),2) AS revenue
  FROM Invoice GROUP BY year)
SELECT year, revenue,
  ROUND(100.0*(revenue - LAG(revenue) OVER (ORDER BY year)) / LAG(revenue) OVER (ORDER BY year),1) AS growth_pct
FROM yearly ORDER BY year;
