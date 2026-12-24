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