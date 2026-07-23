-- Global E-Commerce Customer Intelligence Hub: Cohort Retention Analysis
-- Database Compatibility: PostgreSQL

-- A cohort represents a group of customers who made their first purchase in a specific month.
-- This query tracks how many of those customers returned to purchase in subsequent months.

WITH customer_first_purchase AS (
    -- 1. Identify the first purchase date/month for each customer (their cohort month)
    SELECT
        customer_id,
        MIN(order_date) as first_purchase_date,
        DATE_TRUNC('month', MIN(order_date))::DATE as cohort_month
    FROM orders
    GROUP BY customer_id
),

order_month_intervals AS (
    -- 2. Join orders with first purchase month, and calculate the interval index (Month 0, 1, 2...)
    SELECT
        o.customer_id,
        c.cohort_month,
        DATE_TRUNC('month', o.order_date)::DATE as order_month,
        -- Calculate the difference in months between the purchase date and first purchase date
        (EXTRACT(YEAR FROM o.order_date) - EXTRACT(YEAR FROM c.first_purchase_date)) * 12 +
        (EXTRACT(MONTH FROM o.order_date) - EXTRACT(MONTH FROM c.first_purchase_date)) as month_number
    FROM orders o
    JOIN customer_first_purchase c ON o.customer_id = c.customer_id
),

cohort_sizes AS (
    -- 3. Calculate the total size of each cohort (how many new customers started in that month)
    SELECT
        cohort_month,
        COUNT(DISTINCT customer_id) as cohort_size
    FROM customer_first_purchase
    GROUP BY cohort_month
),

cohort_retention AS (
    -- 4. Count unique active customers in each subsequent month for each cohort
    SELECT
        cohort_month,
        month_number,
        COUNT(DISTINCT customer_id) as active_customers
    FROM order_month_intervals
    GROUP BY cohort_month, month_number
)

-- 5. Final output: Combine metrics to show retention rate percentage over time
SELECT
    r.cohort_month,
    s.cohort_size,
    r.month_number as months_elapsed,
    r.active_customers,
    ROUND((r.active_customers::DECIMAL / s.cohort_size) * 100, 2) as retention_rate_percentage
FROM cohort_retention r
JOIN cohort_sizes s ON r.cohort_month = s.cohort_month
ORDER BY r.cohort_month, r.month_number;


-- ADVANCED: Pivot representation suggestion (for presentation on dashboards)
-- In a BI tool (Power BI/Tableau), this results in a classic triangular heatmap:
-- Cohort Month | Size | Month 0 | Month 1 | Month 2 | Month 3 | ...
-- 2026-01-01   |  3   | 100.0%  |  33.3%  |  33.3%  |  33.3%  | ...
