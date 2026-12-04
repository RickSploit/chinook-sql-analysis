-- Who are the top 5 artists by revenue?
SELECT ar.Name AS artist, ROUND(SUM(il.UnitPrice*il.Quantity),2) AS revenue
FROM InvoiceLine il JOIN Track t USING(TrackId) JOIN Album al USING(AlbumId) JOIN Artist ar USING(ArtistId)
GROUP BY ar.ArtistId ORDER BY revenue DESC LIMIT 5;
