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