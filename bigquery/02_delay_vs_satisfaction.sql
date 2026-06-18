-- QUESTION: Do late deliveries produce lower review scores, and by how much?
-- WHY IT MATTERS: Confirms the causal chain: delay -> bad review -> brand damage.
-- METHOD: JOIN orders to order_reviews, classify delivery, show avg score and star distribution.

WITH delivery_status AS (
    SELECT
        o.order_id,
        CASE
            WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 'Late'
            ELSE 'On-Time'
        END AS delivery_group
    FROM `noon-delivery-investigation.olist_ecommerce.olist_orders_dataset` o
    WHERE
        o.order_status = 'delivered'
        AND o.order_delivered_customer_date IS NOT NULL
        AND o.order_estimated_delivery_date IS NOT NULL
)
SELECT
    ds.delivery_group,
    COUNT(*) AS total_orders_with_review,
    ROUND(AVG(r.review_score), 3) AS avg_review_score,
    ROUND(100.0 * COUNTIF(r.review_score = 1) / COUNT(*), 2) AS pct_1_star,
    ROUND(100.0 * COUNTIF(r.review_score = 2) / COUNT(*), 2) AS pct_2_star,
    ROUND(100.0 * COUNTIF(r.review_score = 3) / COUNT(*), 2) AS pct_3_star,
    ROUND(100.0 * COUNTIF(r.review_score = 4) / COUNT(*), 2) AS pct_4_star,
    ROUND(100.0 * COUNTIF(r.review_score = 5) / COUNT(*), 2) AS pct_5_star
FROM delivery_status ds
JOIN `noon-delivery-investigation.olist_ecommerce.olist_order_reviews_dataset` r ON ds.order_id = r.order_id
GROUP BY ds.delivery_group
ORDER BY ds.delivery_group;
