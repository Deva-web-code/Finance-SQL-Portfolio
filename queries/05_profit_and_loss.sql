-- Report: Monthly Profit & Loss
-- Business question: Are we profitable, and in which months?

WITH monthly_revenue AS (
    SELECT strftime('%Y-%m', sale_date) AS month, SUM(amount) AS revenue
    FROM sales
    GROUP BY month
),
monthly_expenses AS (
    SELECT strftime('%Y-%m', expense_date) AS month, SUM(amount) AS expenses
    FROM expenses
    GROUP BY month
)
SELECT r.month, r.revenue, e.expenses, r.revenue - e.expenses AS profit
FROM monthly_revenue r
INNER JOIN monthly_expenses e ON r.month = e.month
ORDER BY r.month;
