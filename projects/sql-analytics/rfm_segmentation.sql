-- Global E-Commerce Customer Intelligence Hub: RFM Segmentation Analysis
-- Database Compatibility: PostgreSQL

-- RFM stands for Recency, Frequency, and Monetary value. 
-- It is a standard business analytics model used to segment customers.

WITH customer_metrics AS (
    -- 1. Calculate raw Recency, Frequency, and Monetary metrics for each customer
    SELECT
        customer_id,
        -- Recency: Days since last order (using a mock reference date of July 20, 2026)
        EXTRACT(DAY FROM ('2026-07-20 00:00:00'::TIMESTAMP - MAX(order_date))) as recency,
        -- Frequency: Count of distinct orders
        COUNT(DISTINCT order_id) as frequency,
        -- Monetary: Total sum of orders
        SUM(total_amount) as monetary
    FROM orders
    GROUP BY customer_id
),

rfm_scores AS (
    -- 2. Use NTILE(5) to divide metrics into quintiles (scores 1 to 5)
    SELECT
        customer_id,
        recency,
        frequency,
        monetary,
        -- For recency, smaller values are better (ordered DESC so smallest days get score 5)
        NTILE(5) OVER (ORDER BY recency DESC) as r_score,
        -- For frequency and monetary, larger values are better
        NTILE(5) OVER (ORDER BY frequency ASC) as f_score,
        -- Handle case where values are equal or standard ordering is fine
        NTILE(5) OVER (ORDER BY monetary ASC) as m_score
    FROM customer_metrics
)

-- 3. Map RFM scores to business labels/segments
SELECT
    r.customer_id,
    c.first_name || ' ' || c.last_name as customer_name,
    c.email,
    r.recency as days_since_last_order,
    r.frequency as total_orders,
    r.monetary as total_spend,
    r.r_score,
    r.f_score,
    r.m_score,
    r.r_score || r.f_score || r.m_score as rfm_cell,
    -- Determine loyalty segments based on combined scores
    CASE
        WHEN r.r_score >= 4 AND r.f_score >= 4 AND r.m_score >= 4 THEN 'VIP Champion'
        WHEN r.r_score >= 3 AND r.f_score >= 3 THEN 'Loyal Customer'
        WHEN r.r_score >= 4 AND r.f_score = 1 THEN 'New Customer'
        WHEN r.r_score <= 2 AND r.f_score >= 3 THEN 'At Risk of Churn'
        WHEN r.r_score <= 2 AND r.f_score <= 2 THEN 'Lost Customer'
        ELSE 'General Active'
    END as customer_segment
FROM rfm_scores r
JOIN customers c ON r.customer_id = c.customer_id
ORDER BY total_spend DESC;
