-- Global E-Commerce Customer Intelligence Hub: Market Basket Analysis
-- Database Compatibility: PostgreSQL

-- Market Basket Analysis uses transactional history to find products that are purchased
-- together. This query performs self-joins on order items to calculate item pairings.

WITH product_pairs AS (
    -- 1. Self-join order_items to find products purchased in the same order
    SELECT
        a.product_id as product_a_id,
        b.product_id as product_b_id,
        COUNT(*) as pair_count
    FROM order_items a
    JOIN order_items b ON a.order_id = b.order_id
    -- "a.product_id < b.product_id" avoids pairing a product with itself 
    -- and prevents duplicate pairs in reverse order (e.g., matching Mouse + Keyboard AND Keyboard + Mouse)
    WHERE a.product_id < b.product_id
    GROUP BY a.product_id, b.product_id
)

-- 2. Fetch the actual names and categories of both products and list top pairs
SELECT
    p1.name as product_a_name,
    p1.category as product_a_category,
    p2.name as product_b_name,
    p2.category as product_b_category,
    pp.pair_count as purchase_frequency
FROM product_pairs pp
JOIN products p1 ON pp.product_a_id = p1.product_id
JOIN products p2 ON pp.product_b_id = p2.product_id
ORDER BY purchase_frequency DESC, product_a_name ASC
LIMIT 10;
