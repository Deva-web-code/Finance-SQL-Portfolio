# Startup Financial Analytics — SQL Portfolio Project

A small startup finance database (customers, sales, expenses, invoices, payments) with SQL reports that answer the questions a Financial Analyst, Accounting Analyst, or FP&A Analyst gets asked day to day.

**The data is made up.** It was generated for practice and covers January 1 to July 20, 2026.

## Why this project

Instead of "I completed a SQL course," this shows: *I built a database and wrote SQL reports for revenue, top customers, accounts receivable aging, department spend, profit & loss, revenue growth, and reconciliation.*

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

**Note on portability:** built and tested in SQLite (3.25 or newer, for window functions). The date functions need changing in other databases. For example, `strftime('%Y-%m', date_col)` becomes `DATE_FORMAT(date_col, '%Y-%m')` in MySQL or `TO_CHAR(date_col, 'YYYY-MM')` in PostgreSQL, and the `julianday()` subtraction in the AR aging report becomes `DATEDIFF()` in MySQL or plain date subtraction in PostgreSQL.

## Reports

| # | Report | Business Question | Concepts |
|---|--------|-------------------|----------|
| 1 | [Monthly Revenue](queries/01_monthly_revenue.sql) | How much revenue did we generate each month? | GROUP BY, SUM |
| 2 | [Top Customers](queries/02_top_customers.sql) | Who are our highest-value customers? | INNER JOIN, GROUP BY |
| 3 | [AR Aging](queries/03_ar_aging.sql) | Who owes us money, and how overdue, as of July 31, 2026? | CTE, LEFT JOIN, CASE WHEN, date functions |
| 4 | [Expense by Department](queries/04_expense_by_department.sql) | Which departments spend the most? | GROUP BY, HAVING |
| 5 | [Profit & Loss](queries/05_profit_and_loss.sql) | Are we profitable, month by month? | CTE, multi-table aggregation |
| 6 | [Revenue Growth](queries/06_revenue_growth.sql) | Is revenue growing month to month? | Window function (LAG), CTE |
| 7 | [Sales vs. Invoices](queries/07_sales_vs_invoices.sql) | Does what we billed match what we sold? | CTE, LEFT JOIN, COALESCE |

## Key findings

- **One customer is over half of overdue receivables.** Client 12 owes $20,220 of the $37,439 outstanding (54%).
- **A third of what's owed is over 90 days late.**

  | 0–30 days | 31–60 days | 61–90 days | Over 90 days | Total |
  |---|---|---|---|---|
  | $9,468.85 | $5,022.88 | $10,247.06 | $12,699.80 | $37,438.59 |

- **April lost money.** It was the only loss (-$11,020.92) in the seven months of data, because revenue was low while expenses were near their highest.
- **Revenue swings widely.** Monthly growth ranges from -44% to +170% across full months. July is excluded because its data stops on the 20th.

## Known data problem

Sales total $452,212 but invoices total only $183,920, and the two don't reconcile. Report 7 shows the gap by customer. Clients 8 and 12 were even invoiced for more than they bought.

The cause is the practice data: sales and invoices were generated separately, and no column links an invoice to a sale. In a real company, this gap would need investigating before anyone relied on the revenue or receivables figures. A `sale_id` column on `invoices` would allow each one to be traced.

## Tools

SQLite, DB Browser for SQLite.
