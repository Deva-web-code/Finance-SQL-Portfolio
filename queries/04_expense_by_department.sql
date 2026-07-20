-- Report: High-Spend Departments
-- Business question: Which departments are spending the most?

SELECT department, SUM(amount) AS total_spent
FROM expenses
GROUP BY department
HAVING SUM(amount) > 45000
ORDER BY total_spent DESC;
