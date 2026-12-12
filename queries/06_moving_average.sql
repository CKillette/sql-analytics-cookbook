-- 06  Running total and 3-month moving average
-- Concepts: window frames (ROWS BETWEEN), cumulative SUM
-- Question: What does the underlying trend look like once monthly noise is smoothed?

WITH monthly AS (
    SELECT
        strftime('%Y-%m', o.order_date)           AS month,
        SUM(oi.quantity * p.unit_price)           AS revenue
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    JOIN products p     ON p.product_id = oi.product_id
    WHERE o.status = 'completed'
    GROUP BY 1
)
SELECT
    month,
    ROUND(revenue, 0)                                              AS revenue,
    ROUND(AVG(revenue) OVER (ORDER BY month
          ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 0)            AS moving_avg_3m,
    ROUND(SUM(revenue) OVER (ORDER BY month
          ROWS UNBOUNDED PRECEDING), 0)                            AS cumulative_revenue
FROM monthly
ORDER BY month;
