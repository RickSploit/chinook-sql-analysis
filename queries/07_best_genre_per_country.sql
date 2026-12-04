-- What is the top genre in each of the top 5 countries? (top-N per group)
WITH country_genre AS (
  SELECT i.BillingCountry AS country, g.Name AS genre, SUM(il.UnitPrice*il.Quantity) AS revenue
  FROM Invoice i JOIN InvoiceLine il USING(InvoiceId) JOIN Track t USING(TrackId) JOIN Genre g USING(GenreId)
  GROUP BY country, genre),
ranked AS (
  SELECT *, ROW_NUMBER() OVER (PARTITION BY country ORDER BY revenue DESC) AS rn FROM country_genre),
top_countries AS (
  SELECT BillingCountry AS country FROM Invoice GROUP BY country ORDER BY SUM(Total) DESC LIMIT 5)
SELECT r.country, r.genre, ROUND(r.revenue,2) AS revenue
FROM ranked r JOIN top_countries USING(country) WHERE rn = 1 ORDER BY revenue DESC;
