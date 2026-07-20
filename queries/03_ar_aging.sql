-- Report: Accounts Receivable Aging
-- Business question: Who owes us money, and how overdue are they?

SELECT c.name, i.invoice_id, i.amount AS invoice_amount, i.due_date,
       CAST(julianday('now') - julianday(i.due_date) AS INT) AS days_overdue,
       CASE
           WHEN julianday('now') - julianday(i.due_date) > 30 THEN 'Severely Overdue'
           WHEN julianday('now') - julianday(i.due_date) > 0 THEN 'Overdue'
           ELSE 'Not Yet Due'
       END AS aging_status
FROM invoices i
INNER JOIN customers c ON i.customer_id = c.customer_id
LEFT JOIN payments p ON i.invoice_id = p.invoice_id
WHERE p.payment_id IS NULL
ORDER BY days_overdue DESC;
