-- CHECKING PRIMARY KEY DUPLICATES
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT customer_id) AS unique_customer_ids,
    COUNT(*) - COUNT(DISTINCT customer_id) AS duplicate_records
FROM customers;

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT order_id) AS unique_order_ids,
    COUNT(*) - COUNT(DISTINCT order_id) AS duplicate_records
FROM orders;

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT product_id) AS unique_product_ids,
    COUNT(*) - COUNT(DISTINCT product_id) AS duplicate_records
FROM products;

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT seller_id) AS unique_seller_ids,
    COUNT(*) - COUNT(DISTINCT seller_id) AS duplicate_records
FROM sellers;
-- FOR COMPOSITE KEYS
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT CONCAT(order_id, '-', order_item_id))
        AS unique_combinations,
    COUNT(*) -
    COUNT(DISTINCT CONCAT(order_id, '-', order_item_id))
        AS duplicate_records
FROM order_items;

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT CONCAT(order_id, '-', payment_sequential))
        AS unique_combinations,
    COUNT(*) -
    COUNT(DISTINCT CONCAT(order_id, '-', payment_sequential))
        AS duplicate_records
FROM payments;

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT CONCAT(review_id, '-', order_id))
        AS unique_combinations,
    COUNT(*) -
    COUNT(DISTINCT CONCAT(review_id, '-', order_id))
        AS duplicate_records
FROM reviews;
-- BACK TO NORMAL
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT product_category_name) AS unique_categories,
    COUNT(*) - COUNT(DISTINCT product_category_name) AS duplicates
FROM category_translation;

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT geolocation_id) AS unique_ids,
    COUNT(*) - COUNT(DISTINCT geolocation_id) AS duplicates
FROM geolocation;

-- FOREIGN INTEGRITY
SELECT
    COUNT(*) AS total_orders,
    COUNT(c.customer_id) AS matched_customers,
    COUNT(*) - COUNT(c.customer_id) AS unmatched_orders
FROM orders o
LEFT JOIN customers c
    ON o.customer_id = c.customer_id;
    
SELECT
    'Orders → Customers' AS relationship_name,
    COUNT(*) AS total_records,
    COUNT(c.customer_id) AS matched_records,
    COUNT(*) - COUNT(c.customer_id) AS unmatched_records
FROM orders o
LEFT JOIN customers c
    ON o.customer_id = c.customer_id

UNION ALL

SELECT
    'Order Items → Orders',
    COUNT(*),
    COUNT(o.order_id),
    COUNT(*) - COUNT(o.order_id)
FROM order_items oi
LEFT JOIN orders o
    ON oi.order_id = o.order_id

UNION ALL

SELECT
    'Order Items → Products',
    COUNT(*),
    COUNT(p.product_id),
    COUNT(*) - COUNT(p.product_id)
FROM order_items oi
LEFT JOIN products p
    ON oi.product_id = p.product_id

UNION ALL

SELECT
    'Order Items → Sellers',
    COUNT(*),
    COUNT(s.seller_id),
    COUNT(*) - COUNT(s.seller_id)
FROM order_items oi
LEFT JOIN sellers s
    ON oi.seller_id = s.seller_id

UNION ALL

SELECT
    'Payments → Orders',
    COUNT(*),
    COUNT(o.order_id),
    COUNT(*) - COUNT(o.order_id)
FROM payments pay
LEFT JOIN orders o
    ON pay.order_id = o.order_id

UNION ALL

SELECT
    'Reviews → Orders',
    COUNT(*),
    COUNT(o.order_id),
    COUNT(*) - COUNT(o.order_id)
FROM reviews r
LEFT JOIN orders o
    ON r.order_id = o.order_id;
    
-- CHECKING FOR MISSING VALUES
SELECT 'customers.customer_id' AS column_name,
       COUNT(*) AS total_records,
       SUM(customer_id IS NULL) AS missing_values
FROM customers

UNION ALL

SELECT 'customers.customer_unique_id',
       COUNT(*), SUM(customer_unique_id IS NULL)
FROM customers

UNION ALL

SELECT 'orders.customer_id',
       COUNT(*), SUM(customer_id IS NULL)
FROM orders

UNION ALL

SELECT 'orders.order_purchase_timestamp',
       COUNT(*), SUM(order_purchase_timestamp IS NULL)
FROM orders

UNION ALL

SELECT 'orders.order_approved_at',
       COUNT(*), SUM(order_approved_at IS NULL)
FROM orders

UNION ALL

SELECT 'orders.order_delivered_customer_date',
       COUNT(*), SUM(order_delivered_customer_date IS NULL)
FROM orders

UNION ALL

SELECT 'order_items.price',
       COUNT(*), SUM(price IS NULL)
FROM order_items

UNION ALL

SELECT 'order_items.freight_value',
       COUNT(*), SUM(freight_value IS NULL)
FROM order_items

UNION ALL

SELECT 'payments.payment_value',
       COUNT(*), SUM(payment_value IS NULL)
FROM payments

UNION ALL

SELECT 'reviews.review_score',
       COUNT(*), SUM(review_score IS NULL)
FROM reviews

UNION ALL

SELECT 'products.product_category_name',
       COUNT(*), SUM(product_category_name IS NULL)
FROM products

UNION ALL

SELECT 'sellers.seller_id',
       COUNT(*), SUM(seller_id IS NULL)
FROM sellers;

-- INVESTIGATING ORDER MISSING DATES
SELECT
    order_status,
    COUNT(*) AS total_orders,

    SUM(order_approved_at IS NULL)
        AS missing_approval_dates,

    SUM(order_delivered_carrier_date IS NULL)
        AS missing_carrier_dates,

    SUM(order_delivered_customer_date IS NULL)
        AS missing_customer_delivery_dates

FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;


-- NUMERICAL INTEGRITY AND BUSINESS AUDIT
-- 1. Negative or zero product prices
SELECT
    'Order item prices' AS audit,
    COUNT(*) AS total_records,
    SUM(price = 0) AS zero_values,
    SUM(price < 0) AS negative_values
FROM order_items

UNION ALL

-- 2. Freight values
SELECT
    'Freight values',
    COUNT(*),
    SUM(freight_value = 0),
    SUM(freight_value < 0)
FROM order_items

UNION ALL

-- 3. Payment values
SELECT
    'Payment values',
    COUNT(*),
    SUM(payment_value = 0),
    SUM(payment_value < 0)
FROM payments

UNION ALL

-- 4. Review scores outside the expected 1–5 range
SELECT
    'Review scores',
    COUNT(*),
    SUM(review_score = 0),
    SUM(review_score < 0 OR review_score > 5)
FROM reviews

UNION ALL

-- 5. Product weights
SELECT
    'Product weights',
    COUNT(*),
    SUM(product_weight_g = 0),
    SUM(product_weight_g < 0)
FROM products;

-- DATE SEQUENCES CHECK
SELECT
    COUNT(*) AS total_orders,

    SUM(order_approved_at < order_purchase_timestamp)
        AS approval_before_purchase,

    SUM(order_delivered_carrier_date < order_approved_at)
        AS carrier_before_approval,

    SUM(order_delivered_customer_date < order_delivered_carrier_date)
        AS customer_delivery_before_carrier,

    SUM(order_estimated_delivery_date < order_purchase_timestamp)
        AS estimated_delivery_before_purchase

FROM orders;

-- ACTUAL RESULT
SELECT
    order_id,
    order_status,
    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date,

    CASE
        WHEN order_delivered_carrier_date < order_approved_at
            THEN 'Carrier Before Approval'

        WHEN order_delivered_customer_date < order_delivered_carrier_date
            THEN 'Customer Delivery Before Carrier'

    END AS date_issue

FROM orders

WHERE
    order_delivered_carrier_date < order_approved_at
    OR order_delivered_customer_date < order_delivered_carrier_date

ORDER BY order_purchase_timestamp;
-- SAME THING BUT LITTLE TWEAKS
SELECT
    COUNT(*) AS total_affected_orders,

    SUM(
        order_delivered_carrier_date < order_approved_at
    ) AS carrier_before_approval,

    SUM(
        order_delivered_customer_date < order_delivered_carrier_date
    ) AS customer_before_carrier,

    SUM(
        order_delivered_carrier_date < order_approved_at
        AND order_delivered_customer_date < order_delivered_carrier_date
    ) AS violating_both_rules

FROM orders

WHERE
    order_delivered_carrier_date < order_approved_at
    OR order_delivered_customer_date < order_delivered_carrier_date;
    
-- ORDER ITEMS TOTAL AGAINST PAYMENTS TOTAL
WITH item_totals AS (
    SELECT
        order_id,
        SUM(price + freight_value) AS item_total
    FROM order_items
    GROUP BY order_id
),
payment_totals AS (
    SELECT
        order_id,
        SUM(payment_value) AS payment_total
    FROM payments
    GROUP BY order_id
)
SELECT
    COUNT(*) AS compared_orders,
    SUM(ABS(i.item_total - p.payment_total) < 0.01) AS matching_orders,
    SUM(ABS(i.item_total - p.payment_total) >= 0.01) AS mismatched_orders
FROM item_totals i
JOIN payment_totals p
    ON i.order_id = p.order_id;
    
-- PRODUCT CATEGORY COMPLETENESS
SELECT
    COUNT(*) AS total_products,
    SUM(product_category_name IS NULL) AS null_categories,
    SUM(TRIM(COALESCE(product_category_name, '')) = '') AS blank_categories
FROM products;
WITH item_totals AS (
    SELECT
        order_id,
        SUM(price + freight_value) AS item_total
    FROM order_items
    GROUP BY order_id
),
payment_totals AS (
    SELECT
        order_id,
        SUM(payment_value) AS payment_total
    FROM payments
    GROUP BY order_id
)
SELECT
    o.order_status,
    COUNT(*) AS mismatched_orders,
    ROUND(SUM(i.item_total), 2) AS item_total,
    ROUND(SUM(p.payment_total), 2) AS payment_total,
    ROUND(AVG(ABS(i.item_total - p.payment_total)), 2) AS avg_difference
FROM item_totals i
JOIN payment_totals p ON i.order_id = p.order_id
JOIN orders o ON i.order_id = o.order_id
WHERE ABS(i.item_total - p.payment_total) >= 0.01
GROUP BY o.order_status
ORDER BY mismatched_orders DESC;

WITH item_totals AS (
    SELECT
        order_id,
        SUM(price + freight_value) AS item_total
    FROM order_items
    GROUP BY order_id
),
payment_totals AS (
    SELECT
        order_id,
        SUM(payment_value) AS payment_total
    FROM payments
    GROUP BY order_id
)
SELECT
    i.order_id,
    ROUND(i.item_total, 2) AS item_total,
    ROUND(p.payment_total, 2) AS payment_total,
    ROUND(p.payment_total - i.item_total, 2) AS difference,
    o.order_purchase_timestamp
FROM item_totals i
JOIN payment_totals p
    ON i.order_id = p.order_id
JOIN orders o
    ON i.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND ABS(i.item_total - p.payment_total) >= 0.01
ORDER BY ABS(p.payment_total - i.item_total) DESC
LIMIT 20;

WITH item_totals AS (
    SELECT
        order_id,
        COUNT(*) AS item_count,
        SUM(price) AS product_total,
        SUM(freight_value) AS freight_total,
        SUM(price + freight_value) AS item_total
    FROM order_items
    GROUP BY order_id
),
payment_totals AS (
    SELECT
        order_id,
        SUM(payment_value) AS payment_total
    FROM payments
    GROUP BY order_id
),
top_mismatches AS (
    SELECT
        i.order_id,
        i.item_count,
        i.product_total,
        i.freight_total,
        i.item_total,
        p.payment_total,
        p.payment_total - i.item_total AS difference
    FROM item_totals i
    JOIN payment_totals p
        ON i.order_id = p.order_id
    JOIN orders o
        ON i.order_id = o.order_id
    WHERE o.order_status = 'delivered'
      AND ABS(i.item_total - p.payment_total) >= 0.01
    ORDER BY ABS(p.payment_total - i.item_total) DESC
    LIMIT 20
)
SELECT
    t.order_id,
    t.item_count,
    ROUND(t.product_total, 2) AS product_total,
    ROUND(t.freight_total, 2) AS freight_total,
    ROUND(t.item_total, 2) AS item_total,
    p.payment_sequential,
    p.payment_type,
    p.payment_installments,
    ROUND(p.payment_value, 2) AS payment_value,
    ROUND(t.difference, 2) AS total_difference
FROM top_mismatches t
JOIN payments p
    ON t.order_id = p.order_id
ORDER BY ABS(t.difference) DESC, t.order_id, p.payment_sequential;

SELECT
    p.payment_type,
    COUNT(*) AS payment_records,
    COUNT(DISTINCT p.order_id) AS unique_orders,
    ROUND(SUM(p.payment_value), 2) AS total_payment_value,
    ROUND(AVG(p.payment_installments), 2) AS avg_installments,
    SUM(p.payment_value = 0) AS zero_value_records
FROM payments p
GROUP BY p.payment_type
ORDER BY total_payment_value DESC;

SELECT
    p.payment_installments,
    COUNT(*) AS payment_records,
    ROUND(AVG(p.payment_value), 2) AS average_payment,
    ROUND(MIN(p.payment_value), 2) AS minimum_payment,
    ROUND(MAX(p.payment_value), 2) AS maximum_payment
FROM payments p
WHERE p.payment_type = 'credit_card'
GROUP BY p.payment_installments
ORDER BY p.payment_installments;
