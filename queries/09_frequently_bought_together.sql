-- 09  Products frequently bought together (market basket pairs)
-- Concepts: self-join with a < condition to avoid duplicate/mirrored pairs,
--           support and lift
-- Question: Which product pairs appear in the same order more than chance predicts?
-- Lift > 1 means the pair co-occurs more often than if purchases were independent.

WITH basket_count AS (
    SELECT COUNT(DISTINCT order_id) AS n FROM order_items
),
item_support AS (
    SELECT product_id, COUNT(*) AS orders_with_item
    FROM order_items
    GROUP BY product_id
),
pairs AS (
    SELECT a.product_id AS p1, b.product_id AS p2, COUNT(*) AS orders_together
    FROM order_items a
    JOIN order_items b
      ON a.order_id = b.order_id
     AND a.product_id < b.product_id          -- each pair counted once
    GROUP BY a.product_id, b.product_id
)
SELECT
    p1.name                                             AS product_a,
    p2.name                                             AS product_b,
    pr.orders_together,
    ROUND(100.0 * pr.orders_together / bc.n, 2)         AS support_pct,
    ROUND( (1.0 * pr.orders_together / bc.n)
         / ( (1.0 * s1.orders_with_item / bc.n)
           * (1.0 * s2.orders_with_item / bc.n) ), 2)   AS lift
FROM pairs pr
CROSS JOIN basket_count bc
JOIN item_support s1 ON s1.product_id = pr.p1
JOIN item_support s2 ON s2.product_id = pr.p2
JOIN products p1     ON p1.product_id = pr.p1
JOIN products p2     ON p2.product_id = pr.p2
WHERE pr.orders_together >= 30                         -- ignore thin evidence
ORDER BY lift DESC, orders_together DESC
LIMIT 10;
