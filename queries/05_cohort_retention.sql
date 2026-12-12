-- 05  Monthly cohort retention
-- Concepts: cohort assignment, date arithmetic, conditional aggregation
-- Question: Of the customers who signed up in a given month, what % order again
--           1, 2, 3... months later?
-- Output is one row per signup cohort; M1 = % active the month after signup.
-- Limited to cohorts that have had at least 6 months to mature.

WITH cohorts AS (
    SELECT customer_id, strftime('%Y-%m', signup_date) AS cohort_month
    FROM customers
),
activity AS (
    -- one row per customer per month in which they placed a completed order
    SELECT DISTINCT
        c.cohort_month,
        o.customer_id,
        (CAST(strftime('%Y', o.order_date) AS INTEGER) * 12 + CAST(strftime('%m', o.order_date) AS INTEGER))
      - (CAST(substr(c.cohort_month, 1, 4) AS INTEGER) * 12 + CAST(substr(c.cohort_month, 6, 2) AS INTEGER))
        AS months_since_signup
    FROM orders o
    JOIN cohorts c ON c.customer_id = o.customer_id
    WHERE o.status = 'completed'
),
sizes AS (
    SELECT cohort_month, COUNT(*) AS cohort_size FROM cohorts GROUP BY cohort_month
)
SELECT
    s.cohort_month,
    s.cohort_size,
    ROUND(100.0 * COUNT(DISTINCT CASE WHEN a.months_since_signup = 1 THEN a.customer_id END) / s.cohort_size, 1) AS m1_pct,
    ROUND(100.0 * COUNT(DISTINCT CASE WHEN a.months_since_signup = 2 THEN a.customer_id END) / s.cohort_size, 1) AS m2_pct,
    ROUND(100.0 * COUNT(DISTINCT CASE WHEN a.months_since_signup = 3 THEN a.customer_id END) / s.cohort_size, 1) AS m3_pct,
    ROUND(100.0 * COUNT(DISTINCT CASE WHEN a.months_since_signup = 6 THEN a.customer_id END) / s.cohort_size, 1) AS m6_pct
FROM sizes s
LEFT JOIN activity a ON a.cohort_month = s.cohort_month
WHERE s.cohort_month <= '2025-06'
GROUP BY s.cohort_month, s.cohort_size
ORDER BY s.cohort_month;
