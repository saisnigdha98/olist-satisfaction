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

## H6 – 2017 seller onboarding push lowered quality: NOT SUPPORTED
- Seller cohorts: bad reviews 14.6%–15.9% across 2016-Q4 to 2018-Q1; slightly higher for 2017-Q4/2018-Q1, but those sellers mostly sold during the crisis months (timing effect, not quality).
- Fair comparison, same months: new sellers (<90 days) 13.3% vs established 13.5% bad reviews in normal months.
- Feb–Mar 2018: late % tripled for BOTH groups (established 16.3%, new 15.0%) → crisis was system-wide (logistics), not caused by new sellers.
- New sellers were a smaller share of orders during the crisis (~17% vs ~26% normally).
- Implication: no need to tighten onboarding; investigate carriers/logistics for Feb–Mar 2018.


## H7 follow-up – Feb–Mar 2018 logistics check
- Seller handoff (approved → carrier) stayed ~3 days throughout; seller deadline misses normal in Mar 2018 (8.5%), the worst month for lateness.
- Carrier transit (carrier → customer) rose from ~8.5 days (Oct 2017) to 13.4 (Feb 2018) and 13.0 (Mar 2018), back to 8.6 in Apr.
- Every region got 3–4× worse late % in Feb–Mar 2018 (e.g. South 4.2 → 15.9, Southeast 4.7 → 14.9); North/Northeast worst at 27.4%.
- Conclusion: the crisis was in the carrier stage, nationwide, not caused by sellers.
- Data gap: no carrier name in the dataset. Request carrier/route data for Feb–Mar 2018 and any known incidents.
- Side note: high seller deadline misses in Jan–Feb 2017 (22.1%, 17.3%) reflect the platform's early months (low volume).

- Carrier transit (carrier → customer) averaged ~8.5 days in normal months but 13.4 (Feb 2018) and 13.0 (Mar 2018), i.e. 4–5 days slower than usual; back to 8.6 in Apr. No carrier service standard in the data, so "slower" is relative to Olist's own baseline.
- Breadth check: orders with >15 days in carrier transit rose from ~10–13% (normal months) to ~30% in Feb–Mar 2018; >25 days rose from ~2–4% to 11–13%. A broad slowdown, not a few outliers.
- Carrier slowdown actually started in Nov 2017 (>15 days: 20.5% Nov, 25.0% Dec, 19.5% Jan), but late % stayed low in Dec–Jan (7.5%, 5.7%). Possible reason: longer delivery estimates over the holidays. Question for stakeholder: were estimates extended in Dec–Jan but not in Feb–Mar?


## Product & listing quality deep-dive (on-time, single-item orders only)
- Baseline: on-time single-item orders get ~7.5% bad reviews vs 14.7% overall → lateness + split parcels explain about half of all bad reviews.
- Listing: number of photos and description length barely matter (7.1–7.7%), but products with NO listing info get 11.0% (1,144 orders), ~45% higher.
- Weight: very heavy items (10+ kg) get 10.6% vs ~7.4% for others, even when on time. (Unknown weight 21.4% is only 14 orders – not reliable.)
- Complaint themes in bad-review comments (keyword search, Portuguese; minimum estimates):
  - bed_bath_table: "different from listing" 10.6%
  - computers_accessories / electronics / telephony: "defect" 7.9% / 9.6% / 8.6%; telephony "wrong item" 8.6%
  - furniture_decor: "broken" 8.3%
  - office_furniture: "missing parts" 17.0%, "wrong item" 12.0%, "broken" 10.0% (only 100 comments)
- Implication: category-specific fixes – complete listings, accurate bed & bath specs, defect tracking for electronics, packaging/kit checks for furniture.
- Single vs multi-item check (on-time bad reviews with comments): "missing" mentioned in 15.8% of multi-item complaints vs 4.2% single-item (~4×); defect, broken, different and wrong-item complaints are all LOWER for multi-item orders.
- Conclusion: multi-item bad reviews come from incomplete deliveries (split parcels), not product damage. Supports H5. Orders marked "on time" may still be missing parcels, since the delivery date may reflect only the first parcel.


## H8 – Bad experiences stop customers coming back: PARTLY SUPPORTED
- Only 3.0% of 93,350 customers ever placed a 2nd order (any time).
- Fair test (first order Jan 2017–Feb 2018, repeat on a later date within 180 days):
  - First review bad (1–2): 1.68% came back; neutral 1.96%; good (4–5) 2.04%
  - First order late: 1.61% vs on time 2.00%
- Direction is consistent (~20% lower after a bad/late first order), but the gap is small in customers (~14 late, ~26 bad-review) and may partly be chance.
- Key insight: even happy customers return only ~2%, so low retention is mainly a business-model issue (product types, sales channel, no retention programme), not satisfaction. Needs a separate retention strategy.

- Repeat by first-order category (single-item first orders, categories with 500+ customers):
  - Highest: pet_shop 3.16%, fashion_bags_accessories 3.10%, sports_leisure 2.83%, bed_bath_table 2.67% ("restock" products)
  - Lowest: cool_stuff 0.98%, office_furniture 1.12%, unknown 1.20%, luggage 1.21%, computers_accessories 1.31% (one-off/durable products)
  - Repeat among happy customers ≈ repeat for everyone in every category → product type matters far more than satisfaction.
  - bed_bath_table vs computers_accessories: similar bad reviews (13.9% vs 12.9%) but repeat 2.67% vs 1.31% → product type effect.
  - Caution: small counts per category; trust the overall pattern, not small gaps.
- Implication: focus retention (reorder reminders, cross-sell) on restock categories.