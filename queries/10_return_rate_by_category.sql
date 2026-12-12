-- 10  Return and cancellation rate by category and region
-- Concepts: conditional aggregation, HAVING, data-quality style monitoring
-- Question: Where are returns and cancellations concentrated?

SELECT
    p.category,
    c.region,
    COUNT(DISTINCT o.order_id)                                              AS orders,
    ROUND(100.0 * COUNT(DISTINCT CASE WHEN o.status = 'returned'  THEN o.order_id END)
          / COUNT(DISTINCT o.order_id), 1)                                  AS return_rate_pct,
    ROUND(100.0 * COUNT(DISTINCT CASE WHEN o.status = 'cancelled' THEN o.order_id END)
          / COUNT(DISTINCT o.order_id), 1)                                  AS cancel_rate_pct
FROM orders o
JOIN customers c    ON c.customer_id = o.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
JOIN products p     ON p.product_id = oi.product_id
GROUP BY p.category, c.region
HAVING COUNT(DISTINCT o.order_id) >= 100          -- enough volume to trust the rate
ORDER BY return_rate_pct DESC;
