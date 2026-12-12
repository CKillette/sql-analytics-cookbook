-- 08  Time between repeat orders
-- Concepts: LAG() PARTITION BY, julianday() date difference, bucketing with CASE
-- Question: How long do customers wait before ordering again?
--           (Useful for timing win-back emails.)

WITH gaps AS (
    SELECT
        customer_id,
        order_date,
        julianday(order_date)
          - julianday(LAG(order_date) OVER (PARTITION BY customer_id ORDER BY order_date))
            AS days_since_prev
    FROM orders
    WHERE status = 'completed'
)
SELECT
    CASE
        WHEN days_since_prev <= 14  THEN 'a) 0-14 days'
        WHEN days_since_prev <= 30  THEN 'b) 15-30 days'
        WHEN days_since_prev <= 60  THEN 'c) 31-60 days'
        WHEN days_since_prev <= 120 THEN 'd) 61-120 days'
        ELSE                             'e) 120+ days'
    END                                         AS gap_bucket,
    COUNT(*)                                    AS repeat_orders,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_repeats
FROM gaps
WHERE days_since_prev IS NOT NULL      -- drops each customer's first order
GROUP BY gap_bucket
ORDER BY gap_bucket;
