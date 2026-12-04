-- How many tracks in the catalog never sold? (anti-join)
SELECT COUNT(*) AS unsold_tracks,
  (SELECT COUNT(*) FROM Track) AS total_tracks,
  ROUND(100.0*COUNT(*)/(SELECT COUNT(*) FROM Track),1) AS pct_unsold
FROM Track t WHERE NOT EXISTS (SELECT 1 FROM InvoiceLine il WHERE il.TrackId=t.TrackId);
