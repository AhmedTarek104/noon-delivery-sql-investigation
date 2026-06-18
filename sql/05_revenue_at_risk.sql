-- QUESTION: How much revenue was lost to delay-driven churn? What % of total GMV does this represent?
-- WHY IT MATTERS: Converts the retention finding into a financial number that operations/finance
--   teams can act on. Makes the case for investing in delivery SLA improvements.
-- METHOD: Builds on the retention CTE logic from query 03. Joins order_payments to get order value.
--   Sums the first-order payment value for customers who (a) had a late first order and (b) never returned.
--   Compares to total platform GMV for a percentage.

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
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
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
    -- Customers whose first order was late AND who never came back
    SELECT fo.first_order_id
    FROM first_orders fo
    JOIN has_second_order hs ON fo.customer_unique_id = hs.customer_unique_id
    WHERE fo.first_delivery_status = 'Late'
      AND hs.placed_second_order = 0
),

order_values AS (
    SELECT order_id, SUM(payment_value) AS order_value
    FROM order_payments
    GROUP BY order_id
),

total_gmv AS (
    SELECT SUM(payment_value) AS platform_gmv
    FROM order_payments
)

SELECT
    COUNT(DISTINCT clc.first_order_id)              AS churned_late_customers,
    ROUND(SUM(ov.order_value), 2)                   AS revenue_at_risk,
    ROUND(tg.platform_gmv, 2)                       AS total_platform_gmv,
    ROUND(100.0 * SUM(ov.order_value) / tg.platform_gmv, 3) AS pct_of_gmv
FROM churned_late_customers clc
JOIN order_values ov ON clc.first_order_id = ov.order_id
CROSS JOIN total_gmv tg
GROUP BY tg.platform_gmv;
