-- 03  Customer lifetime value and decile analysis
-- Concepts: multi-step CTEs, NTILE()
-- Question: How concentrated is revenue? What share comes from the top 10% of customers?

WITH customer_value AS (
    SELECT
        o.customer_id,
        SUM(oi.quantity * p.unit_price) AS lifetime_value
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    JOIN products p     ON p.product_id = oi.product_id
    WHERE o.status = 'completed'
    GROUP BY o.customer_id
),
ranked AS (
    SELECT
        customer_id,
        lifetime_value,
        NTILE(10) OVER (ORDER BY lifetime_value DESC) AS decile   -- 1 = best customers
    FROM customer_value
)
SELECT
    decile,
    COUNT(*)                                             AS customers,
    ROUND(MIN(lifetime_value), 2)                        AS min_ltv,
    ROUND(AVG(lifetime_value), 2)                        AS avg_ltv,
    ROUND(SUM(lifetime_value), 2)                        AS total_revenue,
    ROUND(100.0 * SUM(lifetime_value)
          / SUM(SUM(lifetime_value)) OVER (), 1)         AS pct_of_revenue
FROM ranked
GROUP BY decile
ORDER BY decile;
