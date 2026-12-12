-- 01  Monthly revenue and month-over-month growth
-- Concepts: CTE, GROUP BY, LAG() window function
-- Question: How is revenue trending, and how fast is it growing month to month?
-- Note: only completed orders count as revenue.

WITH monthly AS (
    SELECT
        strftime('%Y-%m', o.order_date)        AS month,
        ROUND(SUM(oi.quantity * p.unit_price), 2) AS revenue
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    JOIN products p     ON p.product_id = oi.product_id
    WHERE o.status = 'completed'
    GROUP BY 1
)
SELECT
    month,
    revenue,
    LAG(revenue) OVER (ORDER BY month)                       AS prev_month,
    ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY month))
          / LAG(revenue) OVER (ORDER BY month), 1)           AS mom_growth_pct
FROM monthly
ORDER BY month;
