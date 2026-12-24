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

## H2 – North and Northeast get more late deliveries: PARTLY SUPPORTED
- Northeast: 12.8% late, ~2x Southeast (6.1%) and South (5.9%). 6 of the 7 worst states are in the Northeast; worst is AL (21.5% late, 24.5 days).
- North: longest delivery (22.5 days) but only 8.6% late → longer promised dates already work there.
- Implication: Northeast promised dates are too optimistic; adjust them like the North.
- Surprise: Rio de Janeiro (Southeast) is 12.1% late with 18.3% bad reviews on 12,310 orders ≈ 1,490 late orders, more than the whole Northeast (~1,150). Hidden by the Southeast average.
- Late % and bad-review % move together across regions, consistent with H1.

## H5 – Multi-item orders get worse reviews: STRONGLY SUPPORTED
- Bad-review share: 1 item 11.3%, 2 items 25.4%, 3+ items 31.1%.
- Orders with 2+ sellers: 47.1% bad reviews vs 12.3% for 1 seller (~4x), on 1,272 orders.
- These orders are rarely late (2+ sellers: 1.0% late) → not a delivery-speed problem.
- Likely cause: split parcels from different sellers → customers think items are missing; review request may arrive before all parcels.
- Data caution: one delivery date per order may only reflect the first parcel → ask IT.
- Cheap fixes: tell customers parcels arrive separately; send review request after the last parcel.

## H7 – Black Friday 2017 and May 2018 strike caused delivery spikes: PARTLY SUPPORTED
- Black Friday: week of 20 Nov 2017 had 2,915 orders (~2x normal), 17.3% late, 19.9% bad reviews; normal again by mid-December.
- Truckers' strike: small effect. Orders placed the week before (14 May) were 12.1% late; strike weeks only 4.0% and 0.4% late (promised dates likely extended — confirm with stakeholder).
- Biggest crisis: Feb–Mar 2018 (14.1% and 19.0% late; 19.4% and 21.2% bad reviews) — NOT explained by either event → question for stakeholder.
- Bad reviews rise and fall with late delivery month by month (consistent with H1).

## Key reframe – satisfaction is spiking, not slipping
- Bad reviews: ~11–12% in early 2017, ~9.5–10% in Jun–Aug 2018 (best of the period). Delivery also got faster (7.7 days in Aug 2018).
- The problem is recurring delivery crises, not a steady decline.
- Caution: orders still in transit at export are excluded, so the latest months may look slightly better than reality.