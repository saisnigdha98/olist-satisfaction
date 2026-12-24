# Findings – Olist customer satisfaction

Period: Jan 2017 – Aug 2018, delivered orders with a review.

## Overall
- On-time delivery rate: 93.2% (target 93%).
- 14.7% of reviews are 1–2 stars (target: under 10%).
- Typical delivery takes 10 days (median); orders arrive ~12 days earlier than promised on average.

## H1 – Late delivery and low reviews: SUPPORTED
- Late orders: 62.4% get 1–2 stars; on-time orders: 9.2%. Late orders are ~6.8x more likely to get a low review.
- But late orders produce only 32.6% of all low reviews (3,981 of 12,228); 67.4% (8,247) come from on-time orders.
- Implication: fixing delivery helps, but most low reviews have other causes → test H3 (categories), H4 (sellers), H5 (multi-item orders).

## H3 – Product categories (partly supported)
- Bad-review share varies widely by category (14.8%–25.3%), but late-delivery share is almost flat (6.5%–8.0%).
- So category differences are NOT explained by delivery.
- Worst: office_furniture 25.3% (~1 in 4). Bulky categories (office_furniture, bed_bath_table, furniture_decor) are 3 of the top 4.
- "unknown" category (products with no category/description/photos) is 2nd worst at 19.5% → incomplete listings may set wrong expectations.
- Next: test product weight/size directly.

## H4 – A few sellers cause most bad reviews: PARTLY SUPPORTED
- Top 10% of sellers have 72.2% of bad reviews but also 65.3% of orders → mostly because they are big, not much worse.
- Watch list: 21 sellers (0.7% of 2,945) with 50+ reviewed orders and ≥25% bad reviews.
  - They cause 7.6% of bad reviews but bring only 3.5% of revenue → acting on them is a cheap win.
  - Most have low late rates (e.g. 3.9%, 1.7%) → their problem is mostly product/listing, not delivery.
  - One large seller (7c67e144…, 967 orders, 186,570 BRL) needs an account-manager conversation, not removal.
- Even removing all 21 would only cut the bad-review share from 14.7% to ~13.6% → sellers are part of the fix, not all of it.