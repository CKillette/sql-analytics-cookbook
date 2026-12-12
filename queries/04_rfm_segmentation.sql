-- 04  RFM customer segmentation (Recency, Frequency, Monetary)
-- Concepts: date math, NTILE() scoring, CASE-based segment labels
-- Question: Who are our champions, and who is at risk of churning?
-- "Today" is fixed at 2025-12-31 so results are reproducible.

WITH base AS (
    SELECT
        o.customer_id,
        CAST(julianday('2025-12-31') - julianday(MAX(o.order_date)) AS INTEGER) AS recency_days,
        COUNT(DISTINCT o.order_id)                                              AS frequency,
        SUM(oi.quantity * p.unit_price)                                         AS monetary
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    JOIN products p     ON p.product_id = oi.product_id
    WHERE o.status = 'completed'
    GROUP BY o.customer_id
),
scored AS (
    SELECT
        *,
        -- 4 = best on every dimension
        NTILE(4) OVER (ORDER BY recency_days DESC) AS r_score,   -- recent buyers score high
        NTILE(4) OVER (ORDER BY frequency)         AS f_score,
        NTILE(4) OVER (ORDER BY monetary)          AS m_score
    FROM base
)
SELECT
    CASE
        WHEN r_score >= 3 AND f_score >= 3 AND m_score >= 3 THEN 'Champions'
        WHEN r_score >= 3 AND f_score >= 2                  THEN 'Loyal / promising'
        WHEN r_score >= 3                                   THEN 'New or recent'
        WHEN r_score <= 2 AND f_score >= 3                  THEN 'At risk (was valuable)'
        ELSE 'Lapsed / low value'
    END                                  AS segment,
    COUNT(*)                             AS customers,
    ROUND(AVG(recency_days), 0)          AS avg_recency_days,
    ROUND(AVG(frequency), 1)             AS avg_orders,
    ROUND(AVG(monetary), 2)              AS avg_spend
FROM scored
GROUP BY segment
ORDER BY avg_spend DESC;
