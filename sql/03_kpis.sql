-- 03_kpis.sql: analysis queries for the Olist satisfaction project
USE olist;

-- CHECK: vw_orders matches Phase 1 (expect 96,470 orders, 6,534 late, 93.2% on time)
SELECT COUNT(*)                  AS orders,
       COUNT(DISTINCT order_id)  AS unique_orders,
       SUM(is_late)              AS late_orders,
       ROUND(100 * (1 - AVG(is_late)), 1) AS on_time_pct
FROM vw_orders;

-- H1: how likely is a low review for late vs on-time orders?
SELECT CASE WHEN is_late = 1 THEN 'Late' ELSE 'On time' END AS delivery,
       COUNT(*) AS orders,
       ROUND(100 * AVG(is_low_review), 1) AS low_review_pct
FROM vw_orders
WHERE in_period = 1
  AND review_score IS NOT NULL
GROUP BY delivery;

-- H1: what share of ALL low reviews comes from late vs on-time orders?
SELECT CASE WHEN is_late = 1 THEN 'Late' ELSE 'On time' END AS delivery,
       SUM(is_low_review) AS low_reviews,
       ROUND(100 * SUM(is_low_review) / SUM(SUM(is_low_review)) OVER (), 1) AS pct_of_all_low_reviews
FROM vw_orders
WHERE in_period = 1
  AND review_score IS NOT NULL
GROUP BY delivery;

-- H3: categories – late % vs low-review % (categories with 500+ orders)
SELECT category,
       COUNT(DISTINCT order_id)          AS orders,
       ROUND(100 * AVG(is_late), 1)       AS late_pct,
       ROUND(100 * AVG(is_low_review), 1) AS low_review_pct
FROM vw_order_items
WHERE in_period = 1
GROUP BY category
HAVING orders >= 500
ORDER BY low_review_pct DESC
LIMIT 10;




-- H4: sellers with the most bad reviews (50+ reviewed orders)


WITH seller_stats AS (
    SELECT seller_id,
           COUNT(DISTINCT CASE WHEN review_score IS NOT NULL THEN order_id END) AS reviewed_orders,
           COUNT(DISTINCT CASE WHEN is_low_review = 1 THEN order_id END)        AS low_reviews,
           COUNT(DISTINCT CASE WHEN is_late = 1 THEN order_id END)              AS late_orders
    FROM vw_order_items
    WHERE in_period = 1
    GROUP BY seller_id
)
SELECT seller_id,
       reviewed_orders,
       low_reviews,
       ROUND(100 * low_reviews / reviewed_orders, 1) AS low_review_pct,
       ROUND(100 * late_orders / reviewed_orders, 1) AS late_pct
FROM seller_stats
WHERE reviewed_orders >= 50
ORDER BY low_reviews DESC
LIMIT 15;

-- H4: are bad reviews concentrated? Top 10% of sellers: share of bad reviews vs share of orders
WITH seller_stats AS (
    SELECT seller_id,
           COUNT(DISTINCT order_id)                                      AS orders,
           COUNT(DISTINCT CASE WHEN is_low_review = 1 THEN order_id END) AS low_reviews
    FROM vw_order_items
    WHERE in_period = 1
    GROUP BY seller_id
),
ranked AS (
    SELECT seller_id, orders, low_reviews,
           ROW_NUMBER() OVER (ORDER BY low_reviews DESC) AS rn,
           COUNT(*)          OVER () AS n_sellers,
           SUM(low_reviews)  OVER () AS total_low,
           SUM(orders)       OVER () AS total_orders
    FROM seller_stats
)
SELECT MAX(n_sellers) AS sellers,
       ROUND(100 * SUM(CASE WHEN rn <= n_sellers * 0.10 THEN low_reviews END) / MAX(total_low), 1)    AS top10_share_of_low_reviews,
       ROUND(100 * SUM(CASE WHEN rn <= n_sellers * 0.10 THEN orders END)      / MAX(total_orders), 1) AS top10_share_of_orders
FROM ranked;

-- H4: seller watch list (50+ reviewed orders and 25%+ bad reviews)
WITH seller_stats AS (
    SELECT seller_id,
           COUNT(DISTINCT CASE WHEN review_score IS NOT NULL THEN order_id END) AS reviewed_orders,
           COUNT(DISTINCT CASE WHEN is_low_review = 1 THEN order_id END)        AS low_reviews,
           COUNT(DISTINCT CASE WHEN is_late = 1 THEN order_id END)              AS late_orders,
           SUM(price) AS revenue
    FROM vw_order_items
    WHERE in_period = 1
    GROUP BY seller_id
)
SELECT seller_id,
       reviewed_orders,
       low_reviews,
       ROUND(100 * low_reviews / reviewed_orders, 1) AS low_review_pct,
       ROUND(100 * late_orders / reviewed_orders, 1) AS late_pct,
       ROUND(revenue) AS revenue_brl
FROM seller_stats
WHERE reviewed_orders >= 50
  AND low_reviews / reviewed_orders >= 0.25
ORDER BY low_review_pct DESC;

-- H4: watch list impact – how many sellers, share of bad reviews, share of revenue
WITH seller_stats AS (
    SELECT seller_id,
           COUNT(DISTINCT CASE WHEN review_score IS NOT NULL THEN order_id END) AS reviewed_orders,
           COUNT(DISTINCT CASE WHEN is_low_review = 1 THEN order_id END)        AS low_reviews,
           SUM(price) AS revenue
    FROM vw_order_items
    WHERE in_period = 1
    GROUP BY seller_id
),
flagged AS (
    SELECT *,
           CASE WHEN reviewed_orders >= 50
                 AND low_reviews / reviewed_orders >= 0.25 THEN 1 ELSE 0 END AS on_watchlist
    FROM seller_stats
)
SELECT SUM(on_watchlist) AS watchlist_sellers,
       COUNT(*)          AS all_sellers,
       ROUND(100 * SUM(CASE WHEN on_watchlist = 1 THEN low_reviews END) / SUM(low_reviews), 1) AS pct_of_low_reviews,
       ROUND(100 * SUM(CASE WHEN on_watchlist = 1 THEN revenue END)     / SUM(revenue), 1)     AS pct_of_revenue
FROM flagged;



 --- H2 

 -- H2: delivery and reviews by region
SELECT CASE
         WHEN customer_state IN ('AC','AP','AM','PA','RO','RR','TO')           THEN 'North'
         WHEN customer_state IN ('AL','BA','CE','MA','PB','PE','PI','RN','SE') THEN 'Northeast'
         WHEN customer_state IN ('DF','GO','MT','MS')                          THEN 'Center-West'
         WHEN customer_state IN ('ES','MG','RJ','SP')                          THEN 'Southeast'
         WHEN customer_state IN ('PR','RS','SC')                               THEN 'South'
       END AS region,
       COUNT(*)                           AS orders,
       ROUND(AVG(delivery_days), 1)       AS avg_delivery_days,
       ROUND(100 * AVG(is_late), 1)       AS late_pct,
       ROUND(100 * AVG(is_low_review), 1) AS low_review_pct
FROM vw_orders
WHERE in_period = 1
GROUP BY region
ORDER BY late_pct DESC;


-- H2: top 10 states by late delivery (300+ orders)
SELECT customer_state,
       COUNT(*)                           AS orders,
       ROUND(AVG(delivery_days), 1)       AS avg_delivery_days,
       ROUND(100 * AVG(is_late), 1)       AS late_pct,
       ROUND(100 * AVG(is_low_review), 1) AS low_review_pct
FROM vw_orders
WHERE in_period = 1
GROUP BY customer_state
HAVING orders >= 300
ORDER BY late_pct DESC
LIMIT 10;


---H5 

-- H5: reviews by number of items in the order
SELECT CASE WHEN item_count = 1 THEN '1 item'
            WHEN item_count = 2 THEN '2 items'
            ELSE '3+ items' END             AS basket,
       COUNT(*)                            AS orders,
       ROUND(100 * AVG(is_late), 1)        AS late_pct,
       ROUND(100 * AVG(is_low_review), 1)  AS low_review_pct
FROM vw_orders
WHERE in_period = 1
GROUP BY basket
ORDER BY basket;


-- H5: reviews by number of sellers in the order
SELECT CASE WHEN seller_count = 1 THEN '1 seller'
            ELSE '2+ sellers' END           AS sellers_in_order,
       COUNT(*)                            AS orders,
       ROUND(100 * AVG(is_late), 1)        AS late_pct,
       ROUND(100 * AVG(is_low_review), 1)  AS low_review_pct
FROM vw_orders
WHERE in_period = 1
GROUP BY sellers_in_order;


--- H7 


-- H7: monthly trend of delivery and reviews
SELECT order_month,
       COUNT(*)                           AS orders,
       ROUND(AVG(delivery_days), 1)       AS avg_delivery_days,
       ROUND(100 * AVG(is_late), 1)       AS late_pct,
       ROUND(100 * AVG(is_low_review), 1) AS low_review_pct
FROM vw_orders
WHERE in_period = 1
GROUP BY order_month
ORDER BY order_month;


-- H7: weekly view around Black Friday 2017 and the May 2018 strike
SELECT YEARWEEK(order_purchase_timestamp, 3)     AS year_week,
       MIN(DATE(order_purchase_timestamp))        AS week_start,
       COUNT(*)                                   AS orders,
       ROUND(100 * AVG(is_late), 1)               AS late_pct,
       ROUND(100 * AVG(is_low_review), 1)         AS low_review_pct
FROM vw_orders
WHERE (order_purchase_timestamp >= '2017-11-01' AND order_purchase_timestamp < '2018-01-01')
   OR (order_purchase_timestamp >= '2018-05-01' AND order_purchase_timestamp < '2018-07-01')
GROUP BY year_week
ORDER BY year_week;


--- H6


-- H6: seller cohorts (quarter of first sale) – late % and bad-review %
WITH first_sale AS (
    SELECT i.seller_id,
           MIN(o.order_purchase_timestamp) AS first_sale_date
    FROM items i
    JOIN orders o ON o.order_id = i.order_id
    GROUP BY i.seller_id
)
SELECT CONCAT(YEAR(f.first_sale_date), '-Q', QUARTER(f.first_sale_date)) AS seller_cohort,
       COUNT(DISTINCT v.seller_id)          AS sellers,
       COUNT(DISTINCT v.order_id)           AS orders,
       ROUND(100 * AVG(v.is_late), 1)       AS late_pct,
       ROUND(100 * AVG(v.is_low_review), 1) AS low_review_pct
FROM vw_order_items v
JOIN first_sale f ON f.seller_id = v.seller_id
WHERE v.in_period = 1
GROUP BY seller_cohort
ORDER BY seller_cohort;


-- H6: new (<90 days since first sale) vs established sellers, Feb–Mar 2018 vs other months
WITH first_sale AS (
    SELECT i.seller_id,
           MIN(o.order_purchase_timestamp) AS first_sale_date
    FROM items i
    JOIN orders o ON o.order_id = i.order_id
    GROUP BY i.seller_id
),
tagged AS (
    SELECT v.order_id, v.is_late, v.is_low_review,
           CASE WHEN DATEDIFF(o.order_purchase_timestamp, f.first_sale_date) < 90
                THEN 'New seller (<90 days)' ELSE 'Established seller' END AS seller_type,
           CASE WHEN v.order_month IN ('2018-02-01', '2018-03-01')
                THEN 'Feb-Mar 2018' ELSE 'Other months' END AS period
    FROM vw_order_items v
    JOIN orders o     ON o.order_id  = v.order_id
    JOIN first_sale f ON f.seller_id = v.seller_id
    WHERE v.in_period = 1
)
SELECT period,
       seller_type,
       COUNT(DISTINCT order_id)           AS orders,
       ROUND(100 * AVG(is_late), 1)       AS late_pct,
       ROUND(100 * AVG(is_low_review), 1) AS low_review_pct
FROM tagged
GROUP BY period, seller_type
ORDER BY period, seller_type;


--- H7

-- Logistics check: seller handoff vs carrier transit, by month

WITH ship_limit AS (
    SELECT order_id, MAX(shipping_limit_date) AS shipping_limit
    FROM items
    GROUP BY order_id
)
SELECT v.order_month,
       COUNT(*) AS orders,
       ROUND(AVG(DATEDIFF(o.order_delivered_carrier_date, o.order_approved_at)), 1)          AS seller_days,
       ROUND(AVG(DATEDIFF(o.order_delivered_customer_date, o.order_delivered_carrier_date)), 1) AS carrier_days,
       ROUND(100 * AVG(o.order_delivered_carrier_date > s.shipping_limit), 1)                AS seller_missed_pct,
       ROUND(100 * AVG(v.is_late), 1)                                                         AS late_pct
FROM vw_orders v
JOIN orders o     ON o.order_id = v.order_id
JOIN ship_limit s ON s.order_id = v.order_id
WHERE v.in_period = 1
  AND o.order_approved_at IS NOT NULL
  AND o.order_delivered_carrier_date IS NOT NULL
GROUP BY v.order_month
ORDER BY v.order_month;


-- Logistics check: carrier transit and late % by region, Feb–Mar 2018 vs other months


SELECT CASE
         WHEN v.customer_state IN ('AC','AP','AM','PA','RO','RR','TO') THEN 'North'
         WHEN v.customer_state IN ('AL','BA','CE','MA','PB','PE','PI','RN','SE') THEN 'Northeast'
         WHEN v.customer_state IN ('DF','GO','MT','MS') THEN 'Center-West'
         WHEN v.customer_state IN ('ES','MG','RJ','SP') THEN 'Southeast'
         ELSE 'South'
       END AS region,
       CASE WHEN v.order_month IN ('2018-02-01', '2018-03-01')
            THEN 'Feb-Mar 2018' ELSE 'Other months' END AS period,
       COUNT(*) AS orders,
       ROUND(AVG(DATEDIFF(o.order_delivered_customer_date, o.order_delivered_carrier_date)), 1) AS carrier_days,
       ROUND(100 * AVG(v.is_late), 1) AS late_pct
FROM vw_orders v
JOIN orders o ON o.order_id = v.order_id
WHERE v.in_period = 1
  AND o.order_delivered_carrier_date IS NOT NULL
GROUP BY region, period
ORDER BY region, period;


-- Logistics check: share of orders with long carrier transit, by month
-- breadth check 

SELECT v.order_month,
       COUNT(*) AS orders,
       ROUND(AVG(DATEDIFF(o.order_delivered_customer_date, o.order_delivered_carrier_date)), 1) AS carrier_days,
       ROUND(100 * AVG(DATEDIFF(o.order_delivered_customer_date, o.order_delivered_carrier_date) > 15), 1) AS over_15_pct,
       ROUND(100 * AVG(DATEDIFF(o.order_delivered_customer_date, o.order_delivered_carrier_date) > 25), 1) AS over_25_pct
FROM vw_orders v
JOIN orders o ON o.order_id = v.order_id
WHERE v.in_period = 1
  AND o.order_delivered_carrier_date IS NOT NULL
GROUP BY v.order_month
ORDER BY v.order_month;


-- Product quality deep-dive. 


-- Product quality: bad reviews by number of photos (on-time, single-item orders)


SELECT CASE WHEN p.product_photos_qty IS NULL THEN '0 unknown'
            WHEN p.product_photos_qty = 1 THEN '1 photo'
            WHEN p.product_photos_qty <= 3 THEN '2-3 photos'
            ELSE '4+ photos' END AS photos,
       COUNT(*) AS orders,
       ROUND(100 * AVG(v.is_low_review), 1) AS low_review_pct
FROM vw_order_items v
JOIN products p ON p.product_id = v.product_id
WHERE v.in_period = 1 AND v.is_late = 0 AND v.item_count = 1
GROUP BY photos
ORDER BY photos;


-- Product quality: bad reviews by description length (characters)


SELECT CASE WHEN p.product_description_length IS NULL THEN '0 unknown'
            WHEN p.product_description_length < 300  THEN '1 short (<300)'
            WHEN p.product_description_length < 800  THEN '2 medium (300-800)'
            WHEN p.product_description_length < 1500 THEN '3 long (800-1500)'
            ELSE '4 very long (1500+)' END AS description,
       COUNT(*) AS orders,
       ROUND(100 * AVG(v.is_low_review), 1) AS low_review_pct
FROM vw_order_items v
JOIN products p ON p.product_id = v.product_id
WHERE v.in_period = 1 AND v.is_late = 0 AND v.item_count = 1
GROUP BY description
ORDER BY description;


-- Product quality: bad reviews by product weight


SELECT CASE WHEN v.product_weight_g IS NULL THEN '0 unknown'
            WHEN v.product_weight_g < 500   THEN '1 light (<0.5 kg)'
            WHEN v.product_weight_g < 2000  THEN '2 medium (0.5-2 kg)'
            WHEN v.product_weight_g < 10000 THEN '3 heavy (2-10 kg)'
            ELSE '4 very heavy (10+ kg)' END AS weight,
       COUNT(*) AS orders,
       ROUND(100 * AVG(v.is_low_review), 1) AS low_review_pct
FROM vw_order_items v
WHERE v.in_period = 1 AND v.is_late = 0 AND v.item_count = 1
GROUP BY weight
ORDER BY weight;



-- Product quality: complaint themes in bad reviews (on-time, single-item orders)


SELECT v.category,
       COUNT(*) AS bad_reviews_with_comment,
       ROUND(100 * AVG(r.review_comment_message LIKE '%defeit%'), 1) AS defect_pct,
       ROUND(100 * AVG(r.review_comment_message LIKE '%quebr%'
                    OR r.review_comment_message LIKE '%danific%'), 1) AS broken_pct,
       ROUND(100 * AVG(r.review_comment_message LIKE '%diferente%'), 1) AS different_pct,
       ROUND(100 * AVG(r.review_comment_message LIKE '%errad%'), 1) AS wrong_item_pct,
       ROUND(100 * AVG(r.review_comment_message LIKE '%falt%'
                    OR r.review_comment_message LIKE '%incomplet%'), 1) AS missing_pct
FROM vw_order_items v
JOIN reviews r ON r.order_id = v.order_id
WHERE v.in_period = 1 AND v.is_late = 0 AND v.item_count = 1
  AND v.is_low_review = 1
  AND r.review_comment_message IS NOT NULL
  AND r.review_comment_message <> ''
  AND v.category IN ('office_furniture', 'furniture_decor', 'bed_bath_table',
                     'computers_accessories', 'telephony', 'electronics')
GROUP BY v.category
ORDER BY bad_reviews_with_comment DESC;



-- Complaint themes: single-item vs multi-item orders (on-time, bad reviews with a comment)


SELECT CASE WHEN v.item_count = 1 THEN '1 item' ELSE '2+ items' END AS order_type,
       COUNT(*) AS bad_reviews_with_comment,
       ROUND(100 * AVG(r.review_comment_message LIKE '%defeit%'), 1) AS defect_pct,
       ROUND(100 * AVG(r.review_comment_message LIKE '%quebr%'
                    OR r.review_comment_message LIKE '%danific%'), 1) AS broken_pct,
       ROUND(100 * AVG(r.review_comment_message LIKE '%diferente%'), 1) AS different_pct,
       ROUND(100 * AVG(r.review_comment_message LIKE '%errad%'), 1) AS wrong_item_pct,
       ROUND(100 * AVG(r.review_comment_message LIKE '%falt%'
                    OR r.review_comment_message LIKE '%incomplet%'), 1) AS missing_pct
FROM vw_orders v
JOIN reviews r ON r.order_id = v.order_id
WHERE v.in_period = 1
  AND v.is_late = 0
  AND v.is_low_review = 1
  AND r.review_comment_message IS NOT NULL
  AND r.review_comment_message <> ''
GROUP BY order_type
ORDER BY order_type;


-- H8: repeat rate by first-order review


SELECT CASE WHEN first_review_score IS NULL THEN '0 no review'
            WHEN first_review_score <= 2    THEN '1 bad (1-2)'
            WHEN first_review_score = 3     THEN '2 neutral (3)'
            ELSE '3 good (4-5)' END AS first_experience,
       COUNT(*)                            AS customers,
       SUM(came_back_180)                  AS came_back,
       ROUND(100 * AVG(came_back_180), 2)  AS repeat_pct
FROM vw_customer_first_order
WHERE first_date >= '2017-01-01' AND first_date < '2018-03-01'
GROUP BY first_experience
ORDER BY first_experience;


-- H8: repeat rate by whether the first order was late


SELECT CASE WHEN first_late = 1 THEN 'First order late' ELSE 'First order on time' END AS first_delivery,
       COUNT(*)                            AS customers,
       SUM(came_back_180)                  AS came_back,
       ROUND(100 * AVG(came_back_180), 2)  AS repeat_pct
FROM vw_customer_first_order
WHERE first_date >= '2017-01-01' AND first_date < '2018-03-01'
GROUP BY first_delivery;


-- H8 follow-up: repeat rate by category of the first order (single-item first orders)

SELECT v.category,
       COUNT(*)                                     AS customers,
       ROUND(100 * AVG(f.first_low_review), 1)      AS bad_review_pct,
       ROUND(100 * AVG(f.came_back_180), 2)         AS repeat_pct,
       ROUND(100 * AVG(CASE WHEN f.first_review_score >= 4
                            THEN f.came_back_180 END), 2) AS repeat_pct_happy
FROM vw_customer_first_order f
JOIN vw_order_items v ON v.order_id = f.first_order_id
WHERE f.first_date >= '2017-01-01' AND f.first_date < '2018-03-01'
  AND v.item_count = 1
GROUP BY v.category
HAVING customers >= 500
ORDER BY repeat_pct DESC;