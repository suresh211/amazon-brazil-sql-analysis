# Findings

Fourteen questions, answered against 99,441 orders. Below is what the data
actually said — including the four places where it contradicted the brief.

---

## Where the business should act

**1 · Fulfillment capacity belongs in São Paulo, but the concentration is a risk.**
SP sellers handle 70,188 orders — roughly 9× Minas Gerais (7,930) and about
4.5× the combined volume of the next two states. The investment case for SP infrastructure is
unambiguous. The flip side deserves saying out loud: a single state carrying
that share of fulfillment is a concentration risk, and the second-tier states
are where resilience would be bought.

**2 · Credit card is the strongest negotiating position available.**
76,795 payments (74% of volume) at R$163.32 average — the highest average of
any method. Credit card leads on volume *and* value simultaneously, which is
unusual and useful: there is no trade-off to manage in provider talks. Boleto
is a distant second (19,784, R$145.03). Debit card looks respectable on value
(R$142.57) but is only 1.5% of volume, so it should not influence strategy.

**3 · Plan capacity above the historical peak, not to it.**
November 2017 is the peak month at 7,544 orders (Black Friday Brazil). But
January 2018 (7,269), March 2018 (7,211) and April 2018 (6,939) all sit within
~8% of that peak with no seasonal event driving them. Baseline volume had nearly
caught up to the old spike, so provisioning to the 2017 number would
under-serve an ordinary 2018 month.

**4 · Revenue is concentrated in the top five categories.**
Bed/bath/table (R$1.71M), health/beauty (R$1.66M), computer accessories
(R$1.59M), furniture/decor (R$1.43M) and watches/gifts (R$1.43M). The top three
are within 8% of each other, so homepage allocation between them is closer to a
judgement call than the ranking suggests.

---

## Where the data contradicted the brief

These four are the more valuable half of the analysis. In each case the question
assumed a problem that the data does not support.

**5 · There is no dormant seller cohort. (Q7)**
All 3,095 registered sellers have fulfilled at least one order, so the quarterly
re-engagement campaign has no audience. The query returns zero rows — not
because the logic failed, but because the cohort does not exist. Budget
allocated to that campaign should be redirected.

**6 · There are no dead listings. (Q10)**
All 32,951 products have been ordered at least once. Two caveats matter, though:
this is also partly an artefact of how the dataset was assembled — it is built
from transactional history, so genuinely unsold inventory would never appear in
it. On a live catalogue this query would very likely return rows, and it is
worth re-running against the source system before concluding the catalogue is
clean.

**7 · The review-coverage problem is already solved; the depth problem is not. (Q13)**
Only 768 of 99,441 buyers left no review — a 99.2% review rate. A campaign to
convert non-reviewers has an upside ceiling under 800 reviews. The real gap is
elsewhere: 58,256 of 99,224 reviews (58.7%) carry a star rating with **no
written comment**. Written feedback is what drives discoverability and buyer
trust, so the campaign should be re-scoped toward prompting comments from
customers who are already reviewing.

**8 · Regional review score is too flat to prioritise logistics work. (Q12)**
The brief assumed North/Northeast deliveries would score visibly worse. Scores
run 4.19 (AP) to 3.61 (RR) — a 0.58 spread on a 5-point scale, with most states
between 3.9 and 4.2. Worse, both extremes are tiny samples (AP n=67, RR n≈46)
while SP alone carries 41,690 reviews, so ranking by mean puts noise at both
ends. Delivery *time* by state is the sharper diagnostic for partner
conversations.

---

## Operational baselines

**Median delivery: 10 days** across 96,476 delivered orders. The director was
right to specify median over mean — the mean is 12.09 days, dragged up by a tail
of extreme delays. Quoting 12 days would misrepresent what most customers
experience.

**Top customer: R$13,664.08** (`1617b1357756262bfa56ab541c47bc16`), the anchor
profile for the premium loyalty tier.

**Seller performance is severely skewed.** Platform mean is 32.31 orders per
seller but the median seller has just **6**. So "above average" (590 sellers,
19.1%) is a top-slice bar, not a middle one, and qualifying sellers average
138.91 orders. If the Top Seller badge is meant to reward the elite, the mean
works. If it is meant to reward "better than typical", the median threshold
would qualify 1,354 sellers. That is a question of intent for the business, not
a question the SQL can settle.

---

## Data quality issues encountered

| Issue | Scale | Handling |
|---|---|---|
| `product_category_name` is NULL | 610 products → 1,698 joined rows | Filtered out of category reports; MySQL sorts NULLs first, so unfiltered output opens with an unlabelled group |
| `payment_type = 'not_defined'` | 3 rows, R$0.00 | Retained and disclosed rather than silently dropped |
| `payment_value` is order-level | affects all category revenue | Documented as an over-attribution bias on multi-category orders; ranking is stable |
| `customer_id` is per-order | affects all frequency analysis | Repeat behaviour must use `customer_unique_id` |
| Review comments empty | 58,256 of 99,224 (58.7%) | Became a finding in its own right (see #7) |
| No delivery date | orders not yet delivered / cancelled | Excluded from delivery-time calculation |
