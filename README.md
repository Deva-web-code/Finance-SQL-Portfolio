# Startup Financial Analytics — SQL Portfolio Project

A small startup finance database (customers, sales, expenses, invoices, payments) with SQL reports that answer the questions a Financial Analyst, Accounting Analyst, or FP&A Analyst gets asked day to day.

## Why this project

Instead of "I completed a SQL course," this shows: *I built a database and wrote SQL reports for revenue, top customers, accounts receivable aging, department spend, and profit & loss.*

## Schema

Five tables, related by `customer_id` and `invoice_id`:

- **customers** — customer_id, name, industry, location
- **sales** — sale_id, customer_id, amount, sale_date
- **expenses** — expense_id, department, category, amount, expense_date
- **invoices** — invoice_id, customer_id, amount, due_date, status
- **payments** — payment_id, invoice_id, amount, payment_date

Full definitions in [`schema.sql`](schema.sql). Sample data in [`seed_data.sql`](seed_data.sql).

## How to run it

1. Create a new SQLite database (or use MySQL/PostgreSQL — the SQL is nearly identical, see note below).
2. Run `schema.sql` to create the tables.
3. Run `seed_data.sql` to load sample data.
4. Run any file in `queries/` to see that report.

**Note on portability:** built and tested in SQLite. Date functions differ slightly by database — `strftime('%Y-%m', date_col)` (SQLite) becomes `DATE_FORMAT(date_col, '%Y-%m')` in MySQL or `TO_CHAR(date_col, 'YYYY-MM')` in PostgreSQL. Everything else (JOIN, GROUP BY, HAVING, CASE, CTE) is standard SQL and needs no changes.

## Reports

| # | Report | Business Question | Concepts |
|---|--------|-------------------|----------|
| 1 | [Monthly Revenue](queries/01_monthly_revenue.sql) | How much revenue did we generate each month? | GROUP BY, SUM |
| 2 | [Top Customers](queries/02_top_customers.sql) | Who are our highest-value customers? | INNER JOIN, GROUP BY |
| 3 | [AR Aging](queries/03_ar_aging.sql) | Who owes us money, and how overdue? | LEFT JOIN, CASE WHEN, date functions |
| 4 | [Expense by Department](queries/04_expense_by_department.sql) | Which departments spend the most? | GROUP BY, HAVING |
| 5 | [Profit & Loss](queries/05_profit_and_loss.sql) | Are we profitable, month by month? | CTE, multi-table aggregation |

## Key finding

The P&L report surfaced a loss month (April 2026: -$11,020.92) hidden inside an otherwise profitable year — the kind of thing a monthly revenue-only view would miss.

## Tools

SQLite, DB Browser for SQLite.
