# Music Store Sales Analysis (SQL)

Business analysis of the Chinook digital music store database using SQLite: revenue trends, best markets and genres, customer retention, and unsold catalog.

**Dataset:** Chinook sample database (public, open source): https://github.com/lerocha/chinook-database . 11 tables, 412 invoices (2021-2025), 59 customers, 3,503 tracks. The file is included as `chinook.sqlite`.

**Note on the data:** it is a small sample dataset, not real company data. The findings describe this dataset only. The goal of the project is the SQL technique (joins, CTEs, window functions, anti-joins) applied to business questions.

## How to run
```
sqlite3 chinook.sqlite < queries/01_revenue_by_year.sql
```
or `python run_all.py` to run all 10 queries and print the results.

## Skills shown
Multi-table JOINs, aggregation, CTEs, window functions (`LAG`, `RANK`, `ROW_NUMBER`, running `SUM() OVER`, `AVG() OVER`), top-N per group, subqueries, `NOT EXISTS` anti-join.

## Questions, queries and findings

### 1. How much revenue per year, and how fast is it growing?
```sql
WITH yearly AS (
  SELECT strftime('%Y', InvoiceDate) AS year, ROUND(SUM(Total),2) AS revenue
  FROM Invoice GROUP BY year)
SELECT year, revenue,
  ROUND(100.0*(revenue - LAG(revenue) OVER (ORDER BY year)) / LAG(revenue) OVER (ORDER BY year),1) AS growth_pct
FROM yearly ORDER BY year;
```
| year | revenue | growth_pct |
|---|---|---|
| 2021 | 449.46 | None |
| 2022 | 481.45 | 7.1 |
| 2023 | 469.58 | -2.5 |
| 2024 | 477.53 | 1.7 |
| 2025 | 450.58 | -5.6 |

**Finding:** Revenue is flat at roughly 450-480 per year (2021: 449.46, 2025: 450.58). It peaked in 2022 and fell 5.6% in 2025, so there is no growth.

### 2. Which countries bring the most revenue and what share of the total?
```sql
SELECT BillingCountry AS country, COUNT(*) AS invoices, ROUND(SUM(Total),2) AS revenue,
  ROUND(100.0*SUM(Total)/(SELECT SUM(Total) FROM Invoice),1) AS pct_of_total
FROM Invoice GROUP BY country ORDER BY revenue DESC LIMIT 5;
```
| country | invoices | revenue | pct_of_total |
|---|---|---|---|
| USA | 91 | 523.06 | 22.5 |
| Canada | 56 | 303.96 | 13.1 |
| France | 35 | 195.1 | 8.4 |
| Brazil | 35 | 190.1 | 8.2 |
| Germany | 28 | 156.48 | 6.7 |

**Finding:** The USA brings 22.5% of revenue and Canada 13.1%. The top 5 countries make about 59% of the total.

### 3. Which genres sell the most?
```sql
SELECT g.Name AS genre, ROUND(SUM(il.UnitPrice*il.Quantity),2) AS revenue,
  SUM(il.Quantity) AS units,
  RANK() OVER (ORDER BY SUM(il.UnitPrice*il.Quantity) DESC) AS rnk
FROM InvoiceLine il JOIN Track t USING(TrackId) JOIN Genre g USING(GenreId)
GROUP BY g.Name ORDER BY revenue DESC LIMIT 5;
```
| genre | revenue | units | rnk |
|---|---|---|---|
| Rock | 826.65 | 835 | 1 |
| Latin | 382.14 | 386 | 2 |
| Metal | 261.36 | 264 | 3 |
| Alternative & Punk | 241.56 | 244 | 4 |
| TV Shows | 93.53 | 47 | 5 |

**Finding:** Rock is the biggest genre by far (826.65, more than double Latin at 382.14).

### 4. Who are the top 5 artists by revenue?
```sql
SELECT ar.Name AS artist, ROUND(SUM(il.UnitPrice*il.Quantity),2) AS revenue
FROM InvoiceLine il JOIN Track t USING(TrackId) JOIN Album al USING(AlbumId) JOIN Artist ar USING(ArtistId)
GROUP BY ar.ArtistId ORDER BY revenue DESC LIMIT 5;
```
| artist | revenue |
|---|---|
| Iron Maiden | 138.6 |
| U2 | 105.93 |
| Metallica | 90.09 |
| Led Zeppelin | 86.13 |
| Lost | 81.59 |

**Finding:** Iron Maiden leads (138.60), followed by U2 and Metallica. Rock and metal artists dominate.

### 5. Who are the 5 biggest customers and what is their lifetime spend?
```sql
SELECT c.FirstName||' '||c.LastName AS customer, c.Country,
  COUNT(i.InvoiceId) AS orders, ROUND(SUM(i.Total),2) AS lifetime_spend
FROM Customer c JOIN Invoice i USING(CustomerId)
GROUP BY c.CustomerId ORDER BY lifetime_spend DESC LIMIT 5;
```
| customer | Country | orders | lifetime_spend |
|---|---|---|---|
| Helena Holý | Czech Republic | 7 | 49.62 |
| Richard Cunningham | USA | 7 | 47.62 |
| Luis Rojas | Chile | 7 | 46.62 |
| Ladislav Kovács | Hungary | 7 | 45.62 |
| Hugh O'Reilly | Ireland | 7 | 45.62 |

**Finding:** Spend per customer is very even: the top 5 spent 45-50 each over 7 orders. There are no big whales.

### 6. What is the cumulative revenue by month in the last year of data?
```sql
WITH monthly AS (
  SELECT strftime('%Y-%m', InvoiceDate) AS month, SUM(Total) AS revenue
  FROM Invoice WHERE InvoiceDate >= '2025-01-01' GROUP BY month)
SELECT month, ROUND(revenue,2) AS revenue,
  ROUND(SUM(revenue) OVER (ORDER BY month),2) AS cumulative
FROM monthly ORDER BY month;
```
| month | revenue | cumulative |
|---|---|---|
| 2025-01 | 37.62 | 37.62 |
| 2025-02 | 27.72 | 65.34 |
| 2025-03 | 37.62 | 102.96 |
| 2025-04 | 33.66 | 136.62 |
| 2025-05 | 37.62 | 174.24 |
| 2025-06 | 37.62 | 211.86 |
| 2025-07 | 37.62 | 249.48 |
| 2025-08 | 37.62 | 287.1 |
| 2025-09 | 37.62 | 324.72 |
| 2025-10 | 37.62 | 362.34 |
| 2025-11 | 49.62 | 411.96 |
| 2025-12 | 38.62 | 450.58 |

**Finding:** Monthly revenue is almost constant (~37.62), with a bump in November (49.62). Cumulative revenue ends at 450.58.

### 7. What is the top genre in each of the top 5 countries? (top-N per group)
```sql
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
```
| country | genre | revenue |
|---|---|---|
| USA | Rock | 155.43 |
| Canada | Rock | 105.93 |
| Brazil | Rock | 80.19 |
| France | Rock | 64.35 |
| Germany | Rock | 61.38 |

**Finding:** Rock is the number one genre in every one of the top 5 countries, so there is no local taste difference at the top.

### 8. What share of customers bought in more than one year (retention)?
```sql
WITH cust_years AS (
  SELECT CustomerId, COUNT(DISTINCT strftime('%Y', InvoiceDate)) AS active_years FROM Invoice GROUP BY CustomerId)
SELECT active_years, COUNT(*) AS customers,
  ROUND(100.0*COUNT(*)/(SELECT COUNT(*) FROM cust_years),1) AS pct
FROM cust_years GROUP BY active_years ORDER BY active_years;
```
| active_years | customers | pct |
|---|---|---|
| 3 | 13 | 22.0 |
| 4 | 37 | 62.7 |
| 5 | 9 | 15.3 |

**Finding:** Retention is very high: 100% of customers bought in 3 or more different years, 62.7% in 4 years.

### 9. Which support rep's customers generate the most revenue, and how does each compare to the average?
```sql
WITH rep_rev AS (
  SELECT e.FirstName||' '||e.LastName AS rep, COUNT(DISTINCT c.CustomerId) AS customers, SUM(i.Total) AS revenue
  FROM Employee e JOIN Customer c ON c.SupportRepId=e.EmployeeId JOIN Invoice i USING(CustomerId)
  GROUP BY e.EmployeeId)
SELECT rep, customers, ROUND(revenue,2) AS revenue,
  ROUND(revenue - AVG(revenue) OVER (),2) AS diff_from_avg
FROM rep_rev ORDER BY revenue DESC;
```
| rep | customers | revenue | diff_from_avg |
|---|---|---|---|
| Jane Peacock | 21 | 833.04 | 56.84 |
| Margaret Park | 20 | 775.4 | -0.8 |
| Steve Johnson | 18 | 720.16 | -56.04 |

**Finding:** Jane Peacock's customers bring the most revenue (833.04, +56.84 vs the average), but she also has the most customers (21), so the gap is mostly volume.

### 10. How many tracks in the catalog never sold? (anti-join)
```sql
SELECT COUNT(*) AS unsold_tracks,
  (SELECT COUNT(*) FROM Track) AS total_tracks,
  ROUND(100.0*COUNT(*)/(SELECT COUNT(*) FROM Track),1) AS pct_unsold
FROM Track t WHERE NOT EXISTS (SELECT 1 FROM InvoiceLine il WHERE il.TrackId=t.TrackId);
```
| unsold_tracks | total_tracks | pct_unsold |
|---|---|---|
| 1519 | 3503 | 43.4 |

**Finding:** 43.4% of the catalog (1,519 of 3,503 tracks) never sold.

## Summary
The store is mature and stable: flat revenue, very loyal customers, rock-dominated sales in every market, and almost half of the catalog never sold. A business recommendation would be to grow new customers (revenue growth cannot come from the current base) and review the unsold catalog.
