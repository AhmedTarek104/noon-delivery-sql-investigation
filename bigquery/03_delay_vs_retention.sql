-- QUESTION: Of customers whose FIRST order was late, what % placed a second order?
-- WHY IT MATTERS: Core business question — delay -> churn -> lost LTV.
-- METHOD: CTEs using ROW_NUMBER() window function to identify first orders per customer,
--   then measure repeat purchase rate by first-order delivery status.

WITH ranked_orders AS (
    SELECT
        o.order_id,
        o.customer_id,
        c.customer_unique_id,
        o.order_purchase_timestamp,
        o.order_delivered_customer_date,
        o.order_estimated_delivery_date,
        o.order_status,
        ROW_NUMBER() OVER (
            PARTITION BY c.customer_unique_id
            ORDER BY o.order_purchase_timestamp
        ) AS order_rank
    FROM `noon-delivery-investigation.olist_ecommerce.olist_orders_dataset` o
    JOIN `noon-delivery-investigation.olist_ecommerce.olist_customers_dataset` c ON o.customer_id = c.customer_id
    WHERE
        o.order_status = 'delivered'
        AND o.order_delivered_customer_date IS NOT NULL
        AND o.order_estimated_delivery_date IS NOT NULL
),

first_orders AS (
    SELECT
        customer_unique_id,
        order_id AS first_order_id,
        CASE
            WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 'Late'
            ELSE 'On-Time'
        END AS first_delivery_status
    FROM ranked_orders
    WHERE order_rank = 1
),

has_second_order AS (
    SELECT
        customer_unique_id,
        MAX(CASE WHEN order_rank = 2 THEN 1 ELSE 0 END) AS placed_second_order
    FROM ranked_orders
    GROUP BY customer_unique_id
)

SELECT
    fo.first_delivery_status,
    COUNT(*) AS total_customers,
    SUM(hs.placed_second_order) AS returned_customers,
    ROUND(100.0 * SUM(hs.placed_second_order) / COUNT(*), 2) AS repeat_rate_pct
FROM first_orders fo
JOIN has_second_order hs ON fo.customer_unique_id = hs.customer_unique_id
GROUP BY fo.first_delivery_status
ORDER BY fo.first_delivery_status;
