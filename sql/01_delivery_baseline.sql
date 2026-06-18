-- QUESTION: What percentage of orders are delivered late vs on-time, and how has this trended by month?
-- WHY IT MATTERS: Establishes the baseline scale of the delivery problem. If late rate is low,
--   the impact on the business is limited. If it's high, this is a systemic issue worth solving.
-- METHOD: CASE statement to classify each delivered order as late/on-time based on
--   comparing actual vs estimated delivery date. Aggregated by month using strftime().

SELECT
    strftime('%Y-%m', order_purchase_timestamp) AS order_month,
    COUNT(*) AS total_delivered,
    SUM(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 1 ELSE 0 END) AS late_count,
    SUM(CASE WHEN order_delivered_customer_date <= order_estimated_delivery_date THEN 1 ELSE 0 END) AS on_time_count,
    ROUND(
        100.0 * SUM(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 1 ELSE 0 END)
        / COUNT(*), 2
    ) AS late_pct
FROM orders
WHERE
    order_status = 'delivered'
    AND order_delivered_customer_date IS NOT NULL
    AND order_estimated_delivery_date IS NOT NULL
GROUP BY order_month
ORDER BY order_month;
