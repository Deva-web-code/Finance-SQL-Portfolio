-- Report: Month-over-Month Revenue Growth
-- Business question: Is revenue growing or shrinking from month to month?
--
-- July 2026 is a partial month (sales stop on July 20), so its drop is overstated.

WITH monthly_revenue AS (
    SELECT strftime('%Y-%m', sale_date) AS month, SUM(amount) AS revenue
    FROM sales
    GROUP BY month
),
with_previous AS (
    -- LAG looks back one row, which here is the previous month
    SELECT month, revenue, LAG(revenue) OVER (ORDER BY month) AS previous_revenue
    FROM monthly_revenue
)
SELECT month,
       ROUND(revenue, 2) AS revenue,
       ROUND(previous_revenue, 2) AS previous_revenue,
       ROUND((revenue - previous_revenue) * 100.0 / previous_revenue, 1) AS growth_pct
FROM with_previous
ORDER BY month;
