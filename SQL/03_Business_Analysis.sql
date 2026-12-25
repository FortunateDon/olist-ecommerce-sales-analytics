-- SQL BUSINESS ANALYSIS
-- Overall business performance (gross merchandise value gmv)
SELECT
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT o.customer_id) AS total_customers,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS total_gmv,
    ROUND(SUM(oi.price), 2) AS product_sales,
    ROUND(SUM(oi.freight_value), 2) AS total_freight,
    ROUND(SUM(oi.price + oi.freight_value) /
          COUNT(DISTINCT o.order_id), 2) AS average_order_value
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id;

-- Order status distribution
SELECT
    order_status,
    COUNT(*) AS total_orders,
    ROUND(
        COUNT(*) * 100.0 / (SELECT COUNT(*) FROM orders), 2
    ) AS percentage
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;

-- Yearly sales performance
SELECT
    YEAR(o.order_purchase_timestamp) AS sales_year,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS total_gmv,
    ROUND(AVG(oi.price + oi.freight_value), 2) AS avg_item_value
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY YEAR(o.order_purchase_timestamp)
ORDER BY sales_year;

-- Monthly Sales Performance
SELECT
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS sales_month,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS total_gmv,
    ROUND(SUM(oi.price), 2) AS product_sales
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
ORDER BY sales_month;

-- Top 10 Highest Value Order
SELECT
    o.order_id,
    o.order_status,
    COUNT(oi.order_item_id) AS items_purchased,
    ROUND(SUM(oi.price), 2) AS product_total,
    ROUND(SUM(oi.freight_value), 2) AS freight_total,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS order_value
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY o.order_id, o.order_status
ORDER BY order_value DESC
LIMIT 10;


-- Phase two: Product Performance Analysis
-- Top 10 product categories by gmv
SELECT
    COALESCE(NULLIF(ct.product_category_name_english, ''),
             'Unknown / Untranslated') AS category,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    COUNT(*) AS order_item_lines,
    ROUND(SUM(oi.price), 2) AS product_sales,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS total_gmv
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
GROUP BY category
ORDER BY total_gmv DESC
LIMIT 10;


-- Top 10 categories by order items line
SELECT
    COALESCE(NULLIF(ct.product_category_name_english, ''),
             'Unknown / Untranslated') AS category,
    COUNT(*) AS order_item_lines
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
GROUP BY category
ORDER BY order_item_lines DESC
LIMIT 10;


-- Top 10 products by sales value
SELECT
    oi.product_id,
    COALESCE(NULLIF(ct.product_category_name_english, ''),
             'Unknown / Untranslated') AS category,
    COUNT(*) AS order_item_lines,
    ROUND(SUM(oi.price), 2) AS product_sales
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
GROUP BY oi.product_id, category
ORDER BY product_sales DESC
LIMIT 10;


-- Top 10 products by order item lines
SELECT
    oi.product_id,
    COALESCE(NULLIF(ct.product_category_name_english, ''),
             'Unknown / Untranslated') AS category,
    COUNT(*) AS order_item_lines,
    ROUND(SUM(oi.price), 2) AS product_sales
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
GROUP BY oi.product_id, category
ORDER BY order_item_lines DESC
LIMIT 10;


-- Category with the highest average selling price
SELECT
    COALESCE(NULLIF(ct.product_category_name_english, ''),
             'Unknown / Untranslated') AS category,
    COUNT(*) AS order_item_lines,
    ROUND(AVG(oi.price), 2) AS average_selling_price,
    ROUND(SUM(oi.price), 2) AS total_sales
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
GROUP BY category
HAVING COUNT(*) >= 100
ORDER BY average_selling_price DESC
LIMIT 15;


-- Category contribution to product sales
SELECT
    category,
    product_sales,
    ROUND(
        product_sales * 100.0 /
        SUM(product_sales) OVER (), 2
    ) AS sales_contribution_pct
FROM (
    SELECT
        COALESCE(NULLIF(ct.product_category_name_english, ''),
                 'Unknown / Untranslated') AS category,
        SUM(oi.price) AS product_sales
    FROM order_items oi
    JOIN products p
        ON oi.product_id = p.product_id
    LEFT JOIN category_translation ct
        ON p.product_category_name = ct.product_category_name
    GROUP BY category
) AS category_sales
ORDER BY product_sales DESC
LIMIT 15;


-- Phase 3: Customer Analysis
-- Overall Customer Performance
WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        o.order_id,
        SUM(oi.price) AS product_sales
    FROM orders o
    JOIN customers c
        ON o.customer_id = c.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id, o.order_id
)
SELECT
    COUNT(DISTINCT customer_unique_id) AS unique_customers,
    COUNT(DISTINCT order_id) AS delivered_orders,
    ROUND(SUM(product_sales), 2) AS total_product_sales,
    ROUND(AVG(product_sales), 2) AS average_order_value,
    ROUND(SUM(product_sales) /
          COUNT(DISTINCT customer_unique_id), 2) AS average_customer_spend
FROM customer_orders;

-- One Time VS repeat Customers
WITH customer_frequency AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM orders o
    JOIN customers c
        ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT
    CASE
        WHEN total_orders = 1 THEN 'One-time Customer'
        ELSE 'Repeat Customer'
    END AS customer_type,
    COUNT(*) AS customer_count,
    ROUND(COUNT(*) * 100.0 /
          SUM(COUNT(*)) OVER (), 2) AS percentage
FROM customer_frequency
GROUP BY customer_type;

-- Top 10 Customers by Spending
SELECT
    c.customer_unique_id,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS total_product_spend
FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_unique_id
ORDER BY total_product_spend DESC
LIMIT 10;

-- Customer Purchase Frequency
WITH customer_frequency AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM orders o
    JOIN customers c
        ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT
    total_orders,
    COUNT(*) AS number_of_customers
FROM customer_frequency
GROUP BY total_orders
ORDER BY total_orders;

-- Monthly new vs returning customers
WITH customer_monthly AS (
    SELECT
        c.customer_unique_id,
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS purchase_month,
        MIN(DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m'))
            OVER (PARTITION BY c.customer_unique_id) AS first_purchase_month
    FROM orders o
    JOIN customers c
        ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
)
SELECT
    purchase_month,
    COUNT(DISTINCT customer_unique_id) AS active_customers,
    COUNT(DISTINCT CASE
        WHEN purchase_month = first_purchase_month
        THEN customer_unique_id
    END) AS new_customers,
    COUNT(DISTINCT CASE
        WHEN purchase_month > first_purchase_month
        THEN customer_unique_id
    END) AS returning_customers
FROM customer_monthly
GROUP BY purchase_month
ORDER BY purchase_month;

-- Phase: Seller Performance Analysis
-- Overall Seller Performance
SELECT
    COUNT(DISTINCT seller_id) AS total_sellers,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(*) AS total_order_item_lines,
    ROUND(SUM(price), 2) AS total_product_sales,
    ROUND(AVG(price), 2) AS average_item_price
FROM order_items;

-- Top 10 sellers by products sales
SELECT
    oi.seller_id,
    s.seller_city,
    s.seller_state,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    COUNT(*) AS order_item_lines,
    ROUND(SUM(oi.price), 2) AS product_sales
FROM order_items oi
JOIN sellers s
    ON oi.seller_id = s.seller_id
GROUP BY
    oi.seller_id,
    s.seller_city,
    s.seller_state
ORDER BY product_sales DESC
LIMIT 10;

-- Top 10 sellers by order volume
SELECT
    oi.seller_id,
    s.seller_city,
    s.seller_state,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    COUNT(*) AS order_item_lines,
    ROUND(SUM(oi.price), 2) AS product_sales
FROM order_items oi
JOIN sellers s
    ON oi.seller_id = s.seller_id
GROUP BY
    oi.seller_id,
    s.seller_city,
    s.seller_state
ORDER BY total_orders DESC
LIMIT 10;

-- Seller shipping deadline performance
SELECT
    CASE
        WHEN o.order_delivered_carrier_date IS NULL
            THEN 'No Carrier Handover Date'
        WHEN DATE(o.order_delivered_carrier_date)
             <= DATE(oi.shipping_limit_date)
            THEN 'On or Before Deadline'
        ELSE 'After Deadline'
    END AS shipping_performance,
    COUNT(*) AS order_item_lines,
    COUNT(DISTINCT oi.seller_id) AS sellers_involved
FROM order_items oi
JOIN orders o
    ON oi.order_id = o.order_id
GROUP BY shipping_performance
ORDER BY order_item_lines DESC;

-- Top 10 sellers by average items price
SELECT
    oi.seller_id,
    s.seller_city,
    s.seller_state,
    COUNT(*) AS order_item_lines,
    ROUND(AVG(oi.price), 2) AS average_item_price,
    ROUND(SUM(oi.price), 2) AS product_sales
FROM order_items oi
JOIN sellers s
    ON oi.seller_id = s.seller_id
GROUP BY
    oi.seller_id,
    s.seller_city,
    s.seller_state
HAVING COUNT(*) >= 50
ORDER BY average_item_price DESC
LIMIT 10;

-- investigating shipping performance
SELECT
    COUNT(*) AS total_item_lines,

    SUM(
        CASE
            WHEN o.order_delivered_carrier_date IS NULL
            THEN 1 ELSE 0
        END
    ) AS missing_carrier_date,

    SUM(
        CASE
            WHEN o.order_delivered_carrier_date
                 <= oi.shipping_limit_date
            THEN 1 ELSE 0
        END
    ) AS on_or_before_deadline,

    SUM(
        CASE
            WHEN o.order_delivered_carrier_date
                 > oi.shipping_limit_date
            THEN 1 ELSE 0
        END
    ) AS after_deadline,

    MIN(oi.shipping_limit_date) AS earliest_shipping_deadline,
    MAX(oi.shipping_limit_date) AS latest_shipping_deadline

FROM order_items oi
JOIN orders o
    ON oi.order_id = o.order_id;
    
-- inspect it
SELECT
    oi.order_id,
    oi.seller_id,
    oi.shipping_limit_date,
    o.order_delivered_carrier_date,
    TIMESTAMPDIFF(
        HOUR,
        oi.shipping_limit_date,
        o.order_delivered_carrier_date
    ) AS hours_after_deadline
FROM order_items oi
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_delivered_carrier_date IS NOT NULL
ORDER BY hours_after_deadline
LIMIT 15;

-- 1. Check the table structure
SHOW CREATE TABLE order_items;

-- 2. Check whether shipping_limit_date is entirely NULL
SELECT
    COUNT(*) AS total_rows,
    COUNT(shipping_limit_date) AS populated_dates,
    SUM(shipping_limit_date IS NULL) AS null_dates,
    MIN(shipping_limit_date) AS earliest_date,
    MAX(shipping_limit_date) AS latest_date
FROM order_items;

-- 3. Check the derived status column
SELECT
    shipping_deadline_status,
    COUNT(*) AS record_count
FROM order_items
GROUP BY shipping_deadline_status;
SELECT * FROM order_items;

CREATE TEMPORARY TABLE order_items_dates_stage (
    order_id VARCHAR(32),
    order_item_id INT,
    shipping_limit_date DATETIME,
    PRIMARY KEY (order_id, order_item_id)
);

LOAD DATA LOCAL INFILE 'C:/Users/USER/Documents/ECOMMERCE-SALES-ANALYTICS/Cleaned_Data/order_items.csv'
INTO TABLE order_items_dates_stage
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    @order_id,
    @order_item_id,
    @product_id,
    @seller_id,
    @shipping_limit_date,
    @price,
    @freight_value
)
SET
    order_id = @order_id,
    order_item_id = @order_item_id,
    shipping_limit_date =
        STR_TO_DATE(@shipping_limit_date, '%c/%e/%Y %H:%i');
        
SELECT
    COUNT(*) AS total_rows,
    COUNT(shipping_limit_date) AS populated_dates,
    MIN(shipping_limit_date) AS earliest_date,
    MAX(shipping_limit_date) AS latest_date
FROM order_items_dates_stage;

UPDATE order_items oi
JOIN order_items_dates_stage s
    ON oi.order_id = s.order_id
    AND oi.order_item_id = s.order_item_id
SET oi.shipping_limit_date = s.shipping_limit_date;

SELECT
    COUNT(*) AS total_rows,
    COUNT(shipping_limit_date) AS populated_dates,
    SUM(shipping_limit_date IS NULL) AS null_dates,
    MIN(shipping_limit_date) AS earliest_date,
    MAX(shipping_limit_date) AS latest_date
FROM order_items;
ALTER TABLE order_items
ADD COLUMN shipping_deadline_status VARCHAR(50);

UPDATE order_items oi
JOIN orders o
    ON oi.order_id = o.order_id
SET oi.shipping_deadline_status =
    CASE
        WHEN o.order_delivered_carrier_date IS NULL
            THEN 'No Carrier Handover Date'
        WHEN o.order_delivered_carrier_date <= oi.shipping_limit_date
            THEN 'On or Before Deadline'
        ELSE 'After Deadline'
    END;
    
    SELECT
    shipping_deadline_status,
    COUNT(*) AS order_item_lines,
    COUNT(DISTINCT seller_id) AS sellers,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM order_items), 2
    ) AS percentage
FROM order_items
GROUP BY shipping_deadline_status
ORDER BY order_item_lines DESC;


-- sellers with the highest late shipping rates
SELECT
    s.seller_id,
    s.seller_city,
    s.seller_state,
    COUNT(*) AS total_items,
    SUM(oi.shipping_deadline_status = 'After Deadline') AS late_items,
    ROUND(
        SUM(oi.shipping_deadline_status = 'After Deadline')
        * 100.0 / COUNT(*), 2
    ) AS late_shipping_rate
FROM order_items oi
JOIN sellers s
    ON oi.seller_id = s.seller_id
WHERE oi.shipping_deadline_status IN (
    'On or Before Deadline',
    'After Deadline'
)
GROUP BY
    s.seller_id,
    s.seller_city,
    s.seller_state
HAVING COUNT(*) >= 30
ORDER BY late_shipping_rate DESC
LIMIT 15;

-- sellers with the largest late shipping volume
SELECT
    s.seller_id,
    s.seller_city,
    s.seller_state,
    COUNT(*) AS total_items,
    SUM(oi.shipping_deadline_status = 'After Deadline') AS late_items,
    ROUND(
        SUM(oi.shipping_deadline_status = 'After Deadline')
        * 100.0 / COUNT(*), 2
    ) AS late_shipping_rate
FROM order_items oi
JOIN sellers s
    ON oi.seller_id = s.seller_id
WHERE oi.shipping_deadline_status IN (
    'On or Before Deadline',
    'After Deadline'
)
GROUP BY
    s.seller_id,
    s.seller_city,
    s.seller_state
HAVING COUNT(*) >= 100
ORDER BY late_items DESC
LIMIT 15;

-- Delivery Time performed by order status
SELECT
    order_status,
    COUNT(*) AS orders,
    ROUND(AVG(TIMESTAMPDIFF(
        DAY, order_purchase_timestamp,
        order_delivered_customer_date
    )), 2) AS avg_delivery_days,
    ROUND(AVG(TIMESTAMPDIFF(
        DAY, order_purchase_timestamp,
        order_estimated_delivery_date
    )), 2) AS avg_estimated_days
FROM orders
WHERE order_delivered_customer_date IS NOT NULL
GROUP BY order_status
ORDER BY orders DESC;

-- annual delivery performance agaist estimated delivery
SELECT
    CASE
        WHEN order_delivered_customer_date <= order_estimated_delivery_date
            THEN 'Delivered On or Before Estimate'
        ELSE 'Delivered After Estimate'
    END AS delivery_performance,
    COUNT(*) AS orders,
    ROUND(COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM orders
         WHERE order_delivered_customer_date IS NOT NULL), 2
    ) AS percentage
FROM orders
WHERE order_delivered_customer_date IS NOT NULL
GROUP BY delivery_performance;

-- average delivery time by customer date
SELECT
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS delivered_orders,
    ROUND(AVG(TIMESTAMPDIFF(
        DAY, o.order_purchase_timestamp,
        o.order_delivered_customer_date
    )), 2) AS avg_delivery_days,
    ROUND(AVG(TIMESTAMPDIFF(
        DAY, o.order_delivered_customer_date,
        o.order_estimated_delivery_date
    )), 2) AS avg_days_before_estimate
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.order_delivered_customer_date IS NOT NULL
GROUP BY c.customer_state
HAVING COUNT(DISTINCT o.order_id) >= 100
ORDER BY avg_delivery_days DESC;
