-- QUESTION: Which product categories and seller states have the highest late-delivery impact?
-- WHY IT MATTERS: Rank by combined late-rate * volume to find where impact is BIGGEST, not just highest rate.
-- METHOD: GROUP BY with HAVING for minimum volume filter. COUNTIF for boolean aggregation.
--
-- BOM NOTE: product_category_name_translation.csv was uploaded with a UTF-8 BOM (EF BB BF).
-- BigQuery stored the first column as <BOM>product_category_name, making ct.product_category_name
-- unresolvable by its plain name. Two options below:
--
--   OPTION 1 (recommended): Re-upload the clean CSV from data/product_category_name_translation_clean.csv
--             in BigQuery UI (delete table, re-create, upload clean file). Then use the simple query.
--
--   OPTION 2 (no re-upload): Skip the translation join; results show Portuguese category names.
--             All counts, rates, and rankings are identical — only the segment label differs.
--
-- NOTE: Run Part A and Part B as separate queries in the BigQuery console.

-- ═══════════════════════════════════════════════════════════════
-- Part A — OPTION 1 (use this AFTER re-uploading the clean CSV)
-- ═══════════════════════════════════════════════════════════════
SELECT
    'category' AS dimension,
    COALESCE(ct.product_category_name_english, p.product_category_name, 'unknown') AS segment,
    COUNT(*) AS total_orders,
    COUNTIF(o.order_delivered_customer_date > o.order_estimated_delivery_date) AS late_orders,
    ROUND(
        100.0 * COUNTIF(o.order_delivered_customer_date > o.order_estimated_delivery_date)
        / COUNT(*), 2
    ) AS late_rate_pct,
    COUNTIF(o.order_delivered_customer_date > o.order_estimated_delivery_date) AS impact_score
FROM `noon-delivery-investigation.olist_ecommerce.olist_orders_dataset` o
JOIN `noon-delivery-investigation.olist_ecommerce.olist_order_items_dataset` oi ON o.order_id = oi.order_id
JOIN `noon-delivery-investigation.olist_ecommerce.olist_products_dataset` p ON oi.product_id = p.product_id
LEFT JOIN `noon-delivery-investigation.olist_ecommerce.product_category_name_translation` ct
    ON p.product_category_name = ct.product_category_name
WHERE
    o.order_status = 'delivered'
    AND o.order_delivered_customer_date IS NOT NULL
    AND o.order_estimated_delivery_date IS NOT NULL
GROUP BY segment
HAVING COUNT(*) > 100
ORDER BY impact_score DESC
LIMIT 15;

-- ═══════════════════════════════════════════════════════════════
-- Part A — OPTION 2 (no re-upload needed; shows Portuguese names)
-- ═══════════════════════════════════════════════════════════════
/*
SELECT
    'category' AS dimension,
    COALESCE(p.product_category_name, 'unknown') AS segment,
    COUNT(*) AS total_orders,
    COUNTIF(o.order_delivered_customer_date > o.order_estimated_delivery_date) AS late_orders,
    ROUND(
        100.0 * COUNTIF(o.order_delivered_customer_date > o.order_estimated_delivery_date)
        / COUNT(*), 2
    ) AS late_rate_pct,
    COUNTIF(o.order_delivered_customer_date > o.order_estimated_delivery_date) AS impact_score
FROM `noon-delivery-investigation.olist_ecommerce.olist_orders_dataset` o
JOIN `noon-delivery-investigation.olist_ecommerce.olist_order_items_dataset` oi ON o.order_id = oi.order_id
JOIN `noon-delivery-investigation.olist_ecommerce.olist_products_dataset` p ON oi.product_id = p.product_id
WHERE
    o.order_status = 'delivered'
    AND o.order_delivered_customer_date IS NOT NULL
    AND o.order_estimated_delivery_date IS NOT NULL
GROUP BY segment
HAVING COUNT(*) > 100
ORDER BY impact_score DESC
LIMIT 15;
*/

-- ═══════════════════════════════════════════════════════════════
-- Part B: Worst SELLER STATES by late-delivery impact (run separately; no translation join needed)
-- ═══════════════════════════════════════════════════════════════
SELECT
    'seller_state' AS dimension,
    s.seller_state AS segment,
    COUNT(*) AS total_orders,
    COUNTIF(o.order_delivered_customer_date > o.order_estimated_delivery_date) AS late_orders,
    ROUND(
        100.0 * COUNTIF(o.order_delivered_customer_date > o.order_estimated_delivery_date)
        / COUNT(*), 2
    ) AS late_rate_pct,
    COUNTIF(o.order_delivered_customer_date > o.order_estimated_delivery_date) AS impact_score
FROM `noon-delivery-investigation.olist_ecommerce.olist_orders_dataset` o
JOIN `noon-delivery-investigation.olist_ecommerce.olist_order_items_dataset` oi ON o.order_id = oi.order_id
JOIN `noon-delivery-investigation.olist_ecommerce.olist_sellers_dataset` s ON oi.seller_id = s.seller_id
WHERE
    o.order_status = 'delivered'
    AND o.order_delivered_customer_date IS NOT NULL
    AND o.order_estimated_delivery_date IS NOT NULL
GROUP BY s.seller_state
HAVING COUNT(*) > 100
ORDER BY impact_score DESC
LIMIT 10;
