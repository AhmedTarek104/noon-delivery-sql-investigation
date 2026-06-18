-- QUESTION: What percentage of orders are delivered late vs on-time, and how has this trended by month?
-- WHY IT MATTERS: Establishes the baseline scale of the delivery problem.
-- METHOD: CASE statement to classify each delivered order as late/on-time.
--   BigQuery date note: FORMAT_TIMESTAMP used because BQ auto-detected columns as native TIMESTAMP type.

SELECT
    FORMAT_TIMESTAMP('%Y-%m', order_purchase_timestamp) AS order_month,
    COUNT(*) AS total_delivered,
    SUM(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 1 ELSE 0 END) AS late_count,
    SUM(CASE WHEN order_delivered_customer_date <= order_estimated_delivery_date THEN 1 ELSE 0 END) AS on_time_count,
    ROUND(
        100.0 * SUM(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 1 ELSE 0 END)
        / COUNT(*), 2
    ) AS late_pct
FROM `noon-delivery-investigation.olist_ecommerce.olist_orders_dataset`
WHERE
    order_status = 'delivered'
    AND order_delivered_customer_date IS NOT NULL
    AND order_estimated_delivery_date IS NOT NULL
GROUP BY order_month
ORDER BY order_month;
