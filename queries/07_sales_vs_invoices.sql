-- Report: Sales vs. Invoices Reconciliation
-- Business question: Does what we billed each customer match what we sold them?
--
-- Each table is totaled on its own before joining. Joining the raw rows
-- would repeat each sale once per invoice and inflate both totals.

WITH sales_by_customer AS (
    SELECT customer_id, SUM(amount) AS total_sales
    FROM sales
    GROUP BY customer_id
),
invoices_by_customer AS (
    SELECT customer_id, SUM(amount) AS total_invoiced
    FROM invoices
    GROUP BY customer_id
)
SELECT c.name,
       ROUND(COALESCE(s.total_sales, 0), 2) AS total_sales,
       ROUND(COALESCE(i.total_invoiced, 0), 2) AS total_invoiced,
       ROUND(COALESCE(s.total_sales, 0) - COALESCE(i.total_invoiced, 0), 2) AS difference,
       CASE
           WHEN COALESCE(i.total_invoiced, 0) > COALESCE(s.total_sales, 0) THEN 'Invoiced more than sold'
           WHEN COALESCE(i.total_invoiced, 0) < COALESCE(s.total_sales, 0) THEN 'Sold more than invoiced'
           ELSE 'Matches'
       END AS result
FROM customers c
LEFT JOIN sales_by_customer s ON c.customer_id = s.customer_id
LEFT JOIN invoices_by_customer i ON c.customer_id = i.customer_id
ORDER BY difference;
