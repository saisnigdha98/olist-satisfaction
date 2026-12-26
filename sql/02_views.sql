-- 02_views.sql: one clean row per delivered order, ready for KPIs and Tableau
USE olist;

DROP VIEW IF EXISTS vw_orders;

CREATE VIEW vw_orders AS
SELECT
    o.order_id,
    c.customer_unique_id,
    c.customer_state,
    o.order_purchase_timestamp,
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m-01') AS order_month,

    -- Delivery
    DATEDIFF(o.order_delivered_customer_date, o.order_purchase_timestamp)      AS delivery_days,
    DATEDIFF(o.order_delivered_customer_date, o.order_estimated_delivery_date) AS days_vs_estimate,
    CASE WHEN DATE(o.order_delivered_customer_date) > DATE(o.order_estimated_delivery_date)
         THEN 1 ELSE 0 END AS is_late,

    -- Review
    r.review_score,
    CASE WHEN r.review_score IS NULL THEN NULL
         WHEN r.review_score <= 2   THEN 1
         ELSE 0 END AS is_low_review,

    -- Items and money
    i.item_count,
    i.seller_count,
    i.order_value,

    -- 1 = inside our trend period (Jan 2017 – Aug 2018), from log issue 12
    CASE WHEN o.order_purchase_timestamp >= '2017-01-01'
          AND o.order_purchase_timestamp <  '2018-09-01'
         THEN 1 ELSE 0 END AS in_period

FROM orders o
JOIN customers c  ON c.customer_id = o.customer_id
LEFT JOIN reviews r ON r.order_id = o.order_id
LEFT JOIN (
    SELECT order_id,
           COUNT(*)                   AS item_count,
           COUNT(DISTINCT seller_id)  AS seller_count,
           SUM(price + freight_value) AS order_value
    FROM items
    GROUP BY order_id
) i ON i.order_id = o.order_id

WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL;


  
  
  
  DROP VIEW IF EXISTS vw_order_items;

CREATE VIEW vw_order_items AS
SELECT
    i.order_id,
    i.order_item_id,
    i.seller_id,
    s.seller_state,
    i.product_id,
    p.product_category_name_english AS category,
    p.product_weight_g,
    p.product_length_cm * p.product_height_cm * p.product_width_cm AS product_volume_cm3,
    i.price,
    i.freight_value,

    -- Order-level details, borrowed from vw_orders
    vo.customer_state,
    vo.order_month,
    vo.in_period,
    vo.delivery_days,
    vo.is_late,
    vo.review_score,
    vo.is_low_review,
    vo.item_count,
    vo.seller_count

FROM items i
JOIN vw_orders vo     ON vo.order_id  = i.order_id
LEFT JOIN products p  ON p.product_id = i.product_id
LEFT JOIN sellers s   ON s.seller_id  = i.seller_id;




USE olist;


CREATE OR REPLACE VIEW vw_customer_first_order AS
WITH ranked AS (
    SELECT customer_unique_id, order_id, order_purchase_timestamp,
           is_late, review_score, is_low_review,
           ROW_NUMBER() OVER (PARTITION BY customer_unique_id
                              ORDER BY order_purchase_timestamp, order_id) AS rn
    FROM vw_orders
),
first_orders AS (
    SELECT customer_unique_id,
           order_id                 AS first_order_id,    -- NEW
           order_purchase_timestamp AS first_date,
           is_late       AS first_late,
           review_score  AS first_review_score,
           is_low_review AS first_low_review
    FROM ranked
    WHERE rn = 1
)
SELECT f.customer_unique_id, f.first_order_id,             -- NEW
       f.first_date, f.first_late,
       f.first_review_score, f.first_low_review,
       COUNT(*) AS total_orders,
       MAX(CASE WHEN DATE(r.order_purchase_timestamp) > DATE(f.first_date)
                 AND r.order_purchase_timestamp <= f.first_date + INTERVAL 180 DAY
                THEN 1 ELSE 0 END) AS came_back_180
FROM first_orders f
JOIN ranked r ON r.customer_unique_id = f.customer_unique_id
GROUP BY f.customer_unique_id, f.first_order_id, f.first_date, f.first_late,
         f.first_review_score, f.first_low_review;