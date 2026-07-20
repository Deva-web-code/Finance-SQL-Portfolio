-- Report: Monthly Revenue
-- Business question: How much revenue did we generate each month?

SELECT strftime('%Y-%m', sale_date) AS month, SUM(amount) AS total_revenue
FROM sales
GROUP BY month
ORDER BY month;
