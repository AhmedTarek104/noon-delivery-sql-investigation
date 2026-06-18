-- QUESTION: Which product categories and seller states have the highest late-delivery impact,
--   ranked by combined late-rate × volume (not just rate alone)?
-- WHY IT MATTERS: Highest late RATE isn't the same as highest IMPACT. A category with 90% late
--   rate and 10 orders is less important than one with 40% rate and 5,000 orders.
--   Combined score surfaces where operational effort yields the most customer-experience lift.
-- METHOD: GROUP BY with HAVING to filter small-sample noise (min 100 orders).
--   Late impact score = late_rate * total_orders (proportional to absolute late order count).
--   Two separate result sets: by category, then by seller state.

-- ── Part A: Worst categories by late-delivery impact ──────────────────────────────────────────
SELECT * FROM (
    SELECT
        'category' AS dimension,
        COALESCE(ct.product_category_name_english, p.product_category_name, 'unknown') AS segment,
        COUNT(*) AS total_orders,
        SUM(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END) AS late_orders,
        ROUND(
            100.0 * SUM(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END)
            / COUNT(*), 2
        ) AS late_rate_pct,
        SUM(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END) AS impact_score
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    LEFT JOIN category_translation ct ON p.product_category_name = ct.product_category_name
    WHERE
        o.order_status = 'delivered'
        AND o.order_delivered_customer_date IS NOT NULL
        AND o.order_estimated_delivery_date IS NOT NULL
    GROUP BY COALESCE(ct.product_category_name_english, p.product_category_name, 'unknown')
    HAVING COUNT(*) > 100
    ORDER BY impact_score DESC
    LIMIT 15
)

UNION ALL

-- ── Part B: Worst seller states by late-delivery impact ──────────────────────────────────────
SELECT * FROM (
    SELECT
        'seller_state' AS dimension,
        s.seller_state AS segment,
        COUNT(*) AS total_orders,
        SUM(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END) AS late_orders,
        ROUND(
            100.0 * SUM(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END)
            / COUNT(*), 2
        ) AS late_rate_pct,
        SUM(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END) AS impact_score
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN sellers s ON oi.seller_id = s.seller_id
    WHERE
        o.order_status = 'delivered'
        AND o.order_delivered_customer_date IS NOT NULL
        AND o.order_estimated_delivery_date IS NOT NULL
    GROUP BY s.seller_state
    HAVING COUNT(*) > 100
    ORDER BY impact_score DESC
    LIMIT 10
);
