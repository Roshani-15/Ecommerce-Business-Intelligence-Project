-- E-commerce Business Intelligence project SQL analysis
-- Before running: create/import orders, order_items, order_item_refunds,
-- and products tables using your own CSV paths. Update the two LOAD DATA
-- paths below to locations on your computer before executing those imports.

CREATE DATABASE ecommerce_analysis;

USE ecommerce_analysis;
SELECT COUNT(*) FROM orders;
SELECT COUNT(*) FROM order_items;
SELECT COUNT(*) FROM order_item_refunds;
SELECT COUNT(*) FROM products;
USE ecommerce_analysis;

CREATE TABLE website_sessions (
    website_session_id INT,
    created_at DATETIME,
    user_id INT,
    is_repeat_session TINYINT,
    utm_source VARCHAR(100),
    utm_campaign VARCHAR(100),
    utm_content VARCHAR(100),
    device_type VARCHAR(50),
    http_referer VARCHAR(500)
);
SET GLOBAL local_infile = 1;
LOAD DATA LOCAL INFILE
'C:/path/to/ecommerce_project/website_sessions.csv'
INTO TABLE website_sessions
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

CREATE TABLE website_pageviews (
    website_pageview_id INT PRIMARY KEY,
    created_at DATETIME,
    website_session_id INT,
    pageview_url VARCHAR(255)
);
LOAD DATA LOCAL INFILE
'C:/path/to/ecommerce_project/website_pageviews.csv'
INTO TABLE website_pageviews
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

SELECT 'orders' AS table_name, COUNT(*) AS total_rows FROM orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL
SELECT 'order_item_refunds', COUNT(*) FROM order_item_refunds
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'website_sessions', COUNT(*) FROM website_sessions
UNION ALL
SELECT 'website_pageviews', COUNT(*) FROM website_pageviews;
USE ecommerce_analysis;

SELECT
    ROUND(SUM(price_usd), 2) AS total_revenue
FROM order_items;
SELECT
    YEAR(created_at) AS year,
    MONTH(created_at) AS month,
    ROUND(SUM(price_usd), 2) AS monthly_revenue
FROM order_items
GROUP BY
    YEAR(created_at),
    MONTH(created_at)
ORDER BY
    year,
    month;

SELECT
    p.product_name,
    COUNT(*) AS units_sold,
    ROUND(SUM(oi.price_usd), 2) AS total_revenue
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_revenue DESC;

SELECT
    YEAR(created_at) AS year,
    MONTH(created_at) AS month,
    COUNT(DISTINCT order_id) AS total_orders
FROM orders
GROUP BY
    YEAR(created_at),
    MONTH(created_at)
ORDER BY
    year,
    month;
SELECT
    ROUND(SUM(oi.price_usd) / COUNT(DISTINCT o.order_id), 2)
    AS average_order_value
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id;
SELECT
    CASE
        WHEN total_orders = 1 THEN 'One-time Customer'
        ELSE 'Repeat Customer'
    END AS customer_type,
    COUNT(*) AS total_customers
FROM (
    SELECT
        user_id,
        COUNT(DISTINCT order_id) AS total_orders
    FROM orders
    GROUP BY user_id
) AS customer_orders
GROUP BY customer_type;
SELECT
    p.product_name,
    ROUND(SUM(oi.price_usd), 2) AS revenue,
    ROUND(
        SUM(oi.price_usd) * 100 /
        (SELECT SUM(price_usd) FROM order_items),
        2
    ) AS revenue_percentage
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
GROUP BY p.product_id, p.product_name
ORDER BY revenue DESC;

SELECT
    ws.utm_source,
    ROUND(SUM(oi.price_usd), 2) AS total_revenue
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
JOIN website_sessions ws
    ON o.website_session_id = ws.website_session_id
GROUP BY ws.utm_source
ORDER BY total_revenue DESC;

SELECT
    ws.device_type,
    COUNT(DISTINCT ws.website_session_id) AS total_sessions,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(
        COUNT(DISTINCT o.order_id) * 100.0 /
        COUNT(DISTINCT ws.website_session_id),
        2
    ) AS conversion_rate
FROM website_sessions ws
LEFT JOIN orders o
    ON ws.website_session_id = o.website_session_id
GROUP BY ws.device_type
ORDER BY conversion_rate DESC;

SELECT
    YEAR(created_at) AS year,
    MONTH(created_at) AS month,
    ROUND(SUM(price_usd), 2) AS monthly_revenue
FROM order_items
GROUP BY
    YEAR(created_at),
    MONTH(created_at)
ORDER BY
    year,
    month;

SELECT
    o.user_id,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price_usd), 2) AS total_revenue
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY o.user_id
ORDER BY total_revenue DESC
LIMIT 10;

SELECT
    CASE
        WHEN r.order_id IS NOT NULL THEN 'Refunded'
        ELSE 'Not Refunded'
    END AS order_status,
    COUNT(DISTINCT o.order_id) AS total_orders
FROM orders o
LEFT JOIN order_item_refunds r
    ON o.order_id = r.order_id
GROUP BY order_status;

SELECT
    YEAR(created_at) AS year,
    ROUND(SUM(price_usd), 2) AS yearly_revenue
FROM order_items
GROUP BY YEAR(created_at)
ORDER BY year;

SELECT
    CASE
        WHEN customer_orders.total_orders = 1
        THEN 'One-Time Customer'
        ELSE 'Repeat Customer'
    END AS customer_type,
    COUNT(DISTINCT o.user_id) AS total_customers,
    ROUND(SUM(oi.price_usd), 2) AS total_revenue
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
JOIN (
    SELECT
        user_id,
        COUNT(DISTINCT order_id) AS total_orders
    FROM orders
    GROUP BY user_id
) AS customer_orders
    ON o.user_id = customer_orders.user_id
GROUP BY customer_type;

SELECT
    YEAR(oi.created_at) AS year,
    p.product_name,
    ROUND(SUM(oi.price_usd), 2) AS revenue
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
GROUP BY
    YEAR(oi.created_at),
    p.product_name
ORDER BY
    year,
    revenue DESC;

SELECT
    YEAR(first_order_date) AS year,
    MONTH(first_order_date) AS month,
    COUNT(*) AS new_customers
FROM (
    SELECT
        user_id,
        MIN(created_at) AS first_order_date
    FROM orders
    GROUP BY user_id
) AS first_orders
GROUP BY
    YEAR(first_order_date),
    MONTH(first_order_date)
ORDER BY
    year,
    month;
    
   SELECT
    p.product_name,
    COUNT(DISTINCT oi.order_item_id) AS total_items_sold,
    COUNT(DISTINCT r.order_item_id) AS refunded_items,
    ROUND(
        COUNT(DISTINCT r.order_item_id) * 100.0 /
        COUNT(DISTINCT oi.order_item_id),
        2
    ) AS refund_rate
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN order_item_refunds r
    ON oi.order_item_id = r.order_item_id
GROUP BY
    p.product_id,
    p.product_name
ORDER BY refund_rate DESC; 
    
    SELECT
    COUNT(DISTINCT o.user_id) AS total_customers,
    ROUND(SUM(oi.price_usd), 2) AS total_revenue,
    ROUND(
        SUM(oi.price_usd) / COUNT(DISTINCT o.user_id),
        2
    ) AS revenue_per_customer
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id;
    
    SELECT
    ws.device_type,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price_usd), 2) AS total_revenue
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
JOIN website_sessions ws
    ON o.website_session_id = ws.website_session_id
GROUP BY ws.device_type
ORDER BY total_orders DESC;
    
   SELECT
    YEAR(o.created_at) AS year,
    MONTH(o.created_at) AS month,
    COUNT(DISTINCT o.user_id) AS repeat_customers
FROM orders o
JOIN (
    SELECT
        user_id
    FROM orders
    GROUP BY user_id
    HAVING COUNT(DISTINCT order_id) > 1
) AS repeat_users
    ON o.user_id = repeat_users.user_id
GROUP BY
    YEAR(o.created_at),
    MONTH(o.created_at)
ORDER BY
    year,
    month; 
    
    SELECT
    pageview_url,
    COUNT(*) AS total_pageviews
FROM website_pageviews
GROUP BY pageview_url
ORDER BY total_pageviews DESC
LIMIT 10;

SELECT
    YEAR(created_at) AS year,
    COUNT(*) AS total_pageviews
FROM website_pageviews
GROUP BY YEAR(created_at)
ORDER BY year;

SELECT
    wp.pageview_url AS landing_page,
    COUNT(DISTINCT ws.website_session_id) AS total_sessions,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(
        COUNT(DISTINCT o.order_id) * 100.0 /
        COUNT(DISTINCT ws.website_session_id),
        2
    ) AS conversion_rate
FROM website_sessions ws
JOIN (
    SELECT
        website_session_id,
        MIN(website_pageview_id) AS first_pageview_id
    FROM website_pageviews
    GROUP BY website_session_id
) first_pages
    ON ws.website_session_id = first_pages.website_session_id
JOIN website_pageviews wp
    ON first_pages.first_pageview_id = wp.website_pageview_id
LEFT JOIN orders o
    ON ws.website_session_id = o.website_session_id
GROUP BY wp.pageview_url
ORDER BY conversion_rate DESC;


SELECT
    COUNT(DISTINCT wp.website_session_id) AS cart_sessions,
    COUNT(DISTINCT o.order_id) AS completed_orders,
    ROUND(
        COUNT(DISTINCT o.order_id) * 100.0 /
        COUNT(DISTINCT wp.website_session_id),
        2
    ) AS cart_conversion_rate
FROM website_pageviews wp
LEFT JOIN orders o
    ON wp.website_session_id = o.website_session_id
WHERE wp.pageview_url = '/cart';

SELECT
    COUNT(DISTINCT ws.website_session_id) AS total_sessions,

    COUNT(DISTINCT CASE
        WHEN wp.pageview_url = '/products'
        THEN ws.website_session_id
    END) AS product_page_sessions,

    COUNT(DISTINCT CASE
        WHEN wp.pageview_url = '/cart'
        THEN ws.website_session_id
    END) AS cart_sessions,

    COUNT(DISTINCT o.order_id) AS completed_orders

FROM website_sessions ws

LEFT JOIN website_pageviews wp
    ON ws.website_session_id = wp.website_session_id

LEFT JOIN orders o
    ON ws.website_session_id = o.website_session_id;
