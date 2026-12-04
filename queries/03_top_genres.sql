-- Which genres sell the most?
SELECT g.Name AS genre, ROUND(SUM(il.UnitPrice*il.Quantity),2) AS revenue,
  SUM(il.Quantity) AS units,
  RANK() OVER (ORDER BY SUM(il.UnitPrice*il.Quantity) DESC) AS rnk
FROM InvoiceLine il JOIN Track t USING(TrackId) JOIN Genre g USING(GenreId)
GROUP BY g.Name ORDER BY revenue DESC LIMIT 5;
