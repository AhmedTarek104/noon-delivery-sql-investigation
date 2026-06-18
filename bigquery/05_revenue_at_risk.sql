-- QUESTION: How much revenue was lost to delay-driven churn? What % of total GMV?
-- WHY IT MATTERS: Converts retention finding into a financial number for business cases.
-- METHOD: Chains the retention CTE logic with payment value aggregation.
--   BigQuery note: COUNTIF and SUM(IF(...)) replace SQLite CASE/SUM patterns.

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
),

churned_late_customers AS (
    SELECT fo.first_order_id
    FROM first_orders fo
    JOIN has_second_order hs ON fo.customer_unique_id = hs.customer_unique_id
    WHERE fo.first_delivery_status = 'Late'
      AND hs.placed_second_order = 0
),

order_values AS (
    SELECT order_id, SUM(payment_value) AS order_value
    FROM `noon-delivery-investigation.olist_ecommerce.olist_order_payments_dataset`
    GROUP BY order_id
),

total_gmv AS (
    SELECT SUM(payment_value) AS platform_gmv
    FROM `noon-delivery-investigation.olist_ecommerce.olist_order_payments_dataset`
)

SELECT
    COUNT(DISTINCT clc.first_order_id)                       AS churned_late_customers,
    ROUND(SUM(ov.order_value), 2)                            AS revenue_at_risk,
    ROUND(tg.platform_gmv, 2)                                AS total_platform_gmv,
    ROUND(100.0 * SUM(ov.order_value) / tg.platform_gmv, 3) AS pct_of_gmv
FROM churned_late_customers clc
JOIN order_values ov ON clc.first_order_id = ov.order_id
CROSS JOIN total_gmv tg
GROUP BY tg.platform_gmv;
