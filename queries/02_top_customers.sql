-- Report: Top Customers by Revenue
-- Business question: Who are our highest-value customers?

SELECT c.name, c.industry, SUM(s.amount) AS total_revenue
FROM customers c
INNER JOIN sales s ON c.customer_id = s.customer_id
GROUP BY c.name, c.industry
ORDER BY total_revenue DESC
LIMIT 5;
