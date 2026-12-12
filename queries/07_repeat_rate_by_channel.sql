-- 07  Repeat purchase rate and revenue per customer by acquisition channel
-- Concepts: conditional aggregation, subquery-per-customer, comparing segments
-- Question: Which acquisition channels bring customers who actually come back?

WITH per_customer AS (
    SELECT
        c.customer_id,
        c.channel,
        COUNT(DISTINCT o.order_id)                  AS orders,
        COALESCE(SUM(oi.quantity * p.unit_price), 0) AS revenue
    FROM customers c
    LEFT JOIN orders o       ON o.customer_id = c.customer_id AND o.status = 'completed'
    LEFT JOIN order_items oi ON oi.order_id = o.order_id
    LEFT JOIN products p     ON p.product_id = oi.product_id
    GROUP BY c.customer_id
)
SELECT
    channel,
    COUNT(*)                                                         AS customers,
    ROUND(100.0 * SUM(CASE WHEN orders >= 2 THEN 1 ELSE 0 END)
          / COUNT(*), 1)                                             AS repeat_rate_pct,
    ROUND(AVG(orders), 2)                                            AS avg_orders,
    ROUND(AVG(revenue), 2)                                           AS revenue_per_customer
FROM per_customer
GROUP BY channel
ORDER BY repeat_rate_pct DESC;
