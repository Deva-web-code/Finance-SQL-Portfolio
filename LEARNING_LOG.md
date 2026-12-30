# Learning Log — SQL for Finance Portfolio Project

Running notes on what we built and what SQL concepts/queries were used. Updated as we go, finalized at the end.

## Setup
- Built practice database `finance_practice.db` — 5 tables: customers, sales, expenses, invoices, payments (realistic startup data, ~300 rows total)
- Installed DB Browser for SQLite locally (no server setup needed, unlike MySQL Workbench)
- Repo scaffold created: `schema.sql`, `seed_data.sql`, `queries/`

## Concepts covered so far
- `SELECT` / `FROM` / `WHERE` — pick columns, pick table, filter rows
- `ORDER BY ... DESC/ASC` — sort results
- (next: `GROUP BY` + `SUM()` for monthly revenue)

## Query Log

### 1. Sales over $5000, sorted highest first
```sql
SELECT customer_id, amount FROM sales WHERE amount > 5000 ORDER BY amount DESC;
```
Answers: "which sales were our biggest deals?"

### 2. Total expenses by department (worked example, not yet in project)
```sql
SELECT department, SUM(amount) AS total_spent FROM expenses GROUP BY department;
```
Answers: "which department spends the most?"

### 3. Monthly Revenue (Report 1 — saved to queries/01_monthly_revenue.sql)
```sql
SELECT strftime('%Y-%m', sale_date) AS month, SUM(amount) AS total_revenue
FROM sales
GROUP BY month
ORDER BY month;
```
Concept: `GROUP BY` — bucket rows by a shared value, then aggregate per bucket.
Answers: "how much revenue per month?" Confirmed working in DB Browser — 7 rows, Jan–Jul 2026.

### 4. Top Customers by Revenue (Report 2 — queries/02_top_customers.sql)
```sql
SELECT c.name, c.industry, SUM(s.amount) AS total_revenue
FROM customers c
INNER JOIN sales s ON c.customer_id = s.customer_id
GROUP BY c.name, c.industry
ORDER BY total_revenue DESC
LIMIT 5;
```
Concept: `INNER JOIN` — glue two tables together on a shared column (customer_id). Table aliases (`c`, `s`) shorten repeated table names.
Confirmed: Client 4 tops at $48,781.61.

### 5. Accounts Receivable Aging (Report 3 — queries/03_ar_aging.sql)
```sql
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
```
Concepts: `LEFT JOIN` (keep unmatched rows to find invoices with no payment), `CASE WHEN` (if/else labeling), date math with `julianday()`.
Confirmed: 7 unpaid invoices found, worst is Client 9 at 170 days overdue.

**Later update:** the saved report now uses a fixed as-of date (July 31, 2026) and standard aging buckets, so its results no longer change depending on the day it is run. The query above is the first version.

### 6. High-Spend Departments (Report 4 — queries/04_expense_by_department.sql)
```sql
SELECT department, SUM(amount) AS total_spent
FROM expenses
GROUP BY department
HAVING SUM(amount) > 45000
ORDER BY total_spent DESC;
```
Concept: `HAVING` — filters groups after aggregation (WHERE can't do this; WHERE only filters raw rows before grouping).
Confirmed: Sales, Operations, Engineering, Admin over $45k; Marketing correctly excluded.

### 7. Monthly Profit & Loss (Report 5 — queries/05_profit_and_loss.sql)
```sql
WITH monthly_revenue AS (
    SELECT strftime('%Y-%m', sale_date) AS month, SUM(amount) AS revenue
    FROM sales GROUP BY month
),
monthly_expenses AS (
    SELECT strftime('%Y-%m', expense_date) AS month, SUM(amount) AS expenses
    FROM expenses GROUP BY month
)
SELECT r.month, r.revenue, e.expenses, r.revenue - e.expenses AS profit
FROM monthly_revenue r
INNER JOIN monthly_expenses e ON r.month = e.month
ORDER BY r.month;
```
Concept: `CTE` (`WITH ... AS (...)`) — build named temporary results, then join them together.
Confirmed: 7 months of P&L; caught a real loss month (2026-04: -$11,020.92).

### 8. Month-over-Month Growth (Report 6 — queries/06_revenue_growth.sql)
Concept: window function `LAG(revenue) OVER (ORDER BY month)` — read a value from the previous row without collapsing rows the way `GROUP BY` does.
Watch out: July is a partial month, so its -51.9% is overstated.

### 9. Sales vs. Invoices (Report 7 — queries/07_sales_vs_invoices.sql)
Concept: total each table in its own CTE before joining. Joining raw rows would repeat each sale once per invoice and inflate the totals.
Result: $452,212 in sales vs. $183,920 invoiced. The practice data was generated without linking the two.

## All 7 reports complete
Concepts covered end to end: SELECT, WHERE, ORDER BY, GROUP BY, HAVING, INNER JOIN, LEFT JOIN, CASE WHEN, date functions, CTE, window functions (LAG).
