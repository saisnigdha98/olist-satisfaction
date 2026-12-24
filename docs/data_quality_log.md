# Data quality log – Olist customer satisfaction project

Source: Olist Brazilian e-commerce dataset (Kaggle), 9 CSV files.
Profiling notebook: notebooks/01_profiling.ipynb

| # | Table | Issue | Rows affected | Why it matters | Action |
|---|---|---|---|---|---|
| 1 | geolocation | Exact duplicate rows | 261,831 (26%) | Joining directly would multiply rows | Keep one row per zip prefix (average lat/lng) |
| 2 | reviews | review_id not unique | 814 repeated IDs | Cannot be used as primary key | Use order_id as the key |
| 3 | reviews | Orders with 2+ reviews | 547 orders | Would double-count scores | Keep the latest review per order |
| 4 | reviews | Orders with no review | 768 orders | Not usable for review KPIs | Keep for delivery KPIs, exclude from review KPIs |
| 5 | orders | Status "delivered" but no delivery date | 8 orders | On-time status cannot be calculated | Exclude from delivery KPIs |
| 6 | orders | Status "shipped" but never delivered | 1,107 orders | May be lost orders, the worst customer experience | Open question for stakeholder; report separately |
| 7 | customers | customer_id is per order, not per person | 99,441 records vs 96,096 people | Repeat-customer rate would be wrong | Use customer_unique_id for customer analysis |
| 8 | products | Missing category and listing details | 610 products (1.9%) | Cannot group these by category | Label category "unknown" |
| 9 | products | Missing weight and dimensions | 2 products | Cannot test bulky-product hypothesis | Exclude from H3 only |
| 10 | reviews | Empty comment title / message | 88.3% / 58.7% | Normal: most customers only give stars | No action; text analysis uses available comments |
| 11 | orders | Missing approval / carrier dates | 160 / 1,783 | Mostly canceled or unfinished orders | No action; filtered out with delivered-only rule |
| 12 | orders | Sparse months at start and end of data | 2016 (Sep–Dec) and Sep–Oct 2018 | Trend lines would be misleading | Use Jan 2017 – Aug 2018 for trends |
| 13 | orders | No orders at all in Nov 2016 | 1 month | Gap breaks time series | Excluded with rule 12 |
| 14 | orders | Delivered on the same day as purchase | 13 (0.01%) | Possible data error or very fast local delivery | Keep; too few to affect KPIs |
| 15 | orders | Delivery took more than 60 days | 288 (0.3%) | Extreme values pull the mean up | Keep; use median as typical value |
| 16 | orders | Arrived 60+ days before promised date | 34 (0.04%) | Promised date may be wrong | Keep; too few to affect KPIs |
| 17 | items | Orders with 2+ sellers | 1,278 orders (1.3%) | Unclear which seller caused a late order | Count the order against every seller in it |
| 18 | orders / items | Orders with no items | 775 orders | Cannot be linked to sellers or categories | Exclude from seller and category analysis |
| 19 | translation | Categories missing English name | 2 categories | Would show as blank in charts | Add English names manually in cleaning |
| 20 | geolocation | Coordinates outside Brazil | 42 points | Would place postcodes in the wrong location | Removed before averaging per postcode |
| 21 | orders | Canceled orders with a delivery date | 6 orders | Status and dates contradict each other | Keep; excluded anyway by delivered-only rule |