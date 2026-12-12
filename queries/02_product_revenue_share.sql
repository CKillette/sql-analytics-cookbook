-- 02  Product revenue ranking and share of total
-- Concepts: RANK(), SUM() OVER () for a grand total, running (cumulative) share
-- Question: Which products drive revenue, and do a few products dominate (Pareto)?

WITH product_rev AS (
    SELECT
        p.name,
        p.category,
        ROUND(SUM(oi.quantity * p.unit_price), 2) AS revenue
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    JOIN products p     ON p.product_id = oi.product_id
    WHERE o.status = 'completed'
    GROUP BY p.product_id
)
SELECT
    RANK() OVER (ORDER BY revenue DESC)                        AS rank,
    name,
    category,
    revenue,
    ROUND(100.0 * revenue / SUM(revenue) OVER (), 1)           AS pct_of_total,
    ROUND(100.0 * SUM(revenue) OVER (ORDER BY revenue DESC
          ROWS UNBOUNDED PRECEDING) / SUM(revenue) OVER (), 1) AS cumulative_pct
FROM product_rev
ORDER BY rank;
