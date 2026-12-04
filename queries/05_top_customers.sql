-- Who are the 5 biggest customers and what is their lifetime spend?
SELECT c.FirstName||' '||c.LastName AS customer, c.Country,
  COUNT(i.InvoiceId) AS orders, ROUND(SUM(i.Total),2) AS lifetime_spend
FROM Customer c JOIN Invoice i USING(CustomerId)
GROUP BY c.CustomerId ORDER BY lifetime_spend DESC LIMIT 5;
