-- Which support rep's customers generate the most revenue, and how does each compare to the average?
WITH rep_rev AS (
  SELECT e.FirstName||' '||e.LastName AS rep, COUNT(DISTINCT c.CustomerId) AS customers, SUM(i.Total) AS revenue
  FROM Employee e JOIN Customer c ON c.SupportRepId=e.EmployeeId JOIN Invoice i USING(CustomerId)
  GROUP BY e.EmployeeId)
SELECT rep, customers, ROUND(revenue,2) AS revenue,
  ROUND(revenue - AVG(revenue) OVER (),2) AS diff_from_avg
FROM rep_rev ORDER BY revenue DESC;
