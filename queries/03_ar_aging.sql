-- Report: Accounts Receivable Aging
-- Business question: Who owes us money, and how overdue are they?
--
-- Uses a fixed as-of date so the report gives the same answer every time.
-- To run it for another date, change the date in as_of.

WITH as_of AS (
    SELECT '2026-07-31' AS report_date
),
paid AS (
    -- Total paid per invoice by the report date, so partial payments count
    SELECT invoice_id, SUM(amount) AS amount_paid
    FROM payments
    WHERE payment_date <= (SELECT report_date FROM as_of)
    GROUP BY invoice_id
),
open_invoices AS (
    SELECT i.customer_id,
           i.amount - COALESCE(p.amount_paid, 0) AS balance,
           julianday(a.report_date) - julianday(i.due_date) AS days_overdue
    FROM invoices i
    CROSS JOIN as_of a
    LEFT JOIN paid p ON i.invoice_id = p.invoice_id
    WHERE i.amount - COALESCE(p.amount_paid, 0) > 0.005  -- ignore rounding
)
SELECT c.name,
       ROUND(SUM(CASE WHEN o.days_overdue < 0 THEN o.balance ELSE 0 END), 2) AS not_yet_due,
       ROUND(SUM(CASE WHEN o.days_overdue BETWEEN 0 AND 30 THEN o.balance ELSE 0 END), 2) AS days_0_30,
       ROUND(SUM(CASE WHEN o.days_overdue BETWEEN 31 AND 60 THEN o.balance ELSE 0 END), 2) AS days_31_60,
       ROUND(SUM(CASE WHEN o.days_overdue BETWEEN 61 AND 90 THEN o.balance ELSE 0 END), 2) AS days_61_90,
       ROUND(SUM(CASE WHEN o.days_overdue > 90 THEN o.balance ELSE 0 END), 2) AS days_over_90,
       ROUND(SUM(o.balance), 2) AS total_owed
FROM open_invoices o
INNER JOIN customers c ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.name
ORDER BY total_owed DESC;
