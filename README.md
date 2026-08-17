# Amazon Brazil E-Commerce Analysis — SQL

Fourteen business questions answered against a 99,441-order Brazilian
e-commerce database, using MySQL 8. Every figure in this repository was produced
by running the committed queries against the source data; nothing is estimated.

**The short version:** four of the fourteen questions turned out to be built on
assumptions the data does not support. Those four are documented as prominently
as the ten that worked, because a dormant-seller campaign with no dormant sellers
is a more useful thing to discover than a correct `GROUP BY`.

---

## Repository layout

```
├── queries/          14 annotated .sql files, one per question
├── results/          CSV output from each query — verifiable, not retyped
├── docs/
│   ├── data_dictionary.md    schema, grain, and the traps in it
│   └── findings.md           what the data said, including where it pushed back
└── presentation/     slide deck (PPTX + PDF)
```

Each file in `queries/` opens with the business need, the reasoning behind the
approach, any limitation worth disclosing, and the verified result. They are
meant to be read, not just executed.

---

## The dataset

![Schema](docs/schema.svg)

| Table | Rows | Grain |
|---|---:|---|
| `orders` | 99,441 | one row per order |
| `customers` | 99,441 | one row per order-time customer record |
| `order_items` | 112,650 | one row per line item |
| `order_payments` | 103,886 | one row per payment instrument |
| `order_reviews` | 99,224 | one row per review |
| `products` | 32,951 | one row per product |
| `sellers` | 3,095 | one row per seller |

Coverage runs September 2016 – October 2018, with usable volume from
January 2017 onward.

---

## Headline results

| # | Question | Answer |
|---|---|---|
| 1 | Orders by seller state | **SP 70,188** — 9× the next state |
| 2 | Cumulative revenue by category | Running total per category; 115,903 rows |
| 3 | Dominant payment method | **credit_card** — 76,795 uses (74%), R$163.32 avg |
| 4 | Highest-spending customer | **R$13,664.08** |
| 5 | Review score by category | 4.64 high → 2.50 low, but see sample-size caveat |
| 6 | Orders per customer by state | 1.00 everywhere — *the question needs rephrasing* |
| 7 | Sellers who never sold | **0** — the cohort does not exist |
| 8 | Top category by revenue | **cama_mesa_banho R$1.71M** |
| 9 | Median delivery time | **10 days** (mean is 12.09 — the skew matters) |
| 10 | Products never ordered | **0** — partly a dataset artefact |
| 11 | Sellers above average | **590 of 3,095** (19.1%) |
| 12 | Review score by state | 4.19 → 3.61 — *too flat to act on* |
| 13 | Buyers who never reviewed | **768** — a 99.2% review rate |
| 14 | Peak order month | **November 2017** — 7,544 orders |

Full reasoning in [`docs/findings.md`](docs/findings.md).

---

## Four questions the data argued with

**Q6 — "How does order frequency vary by customer location?"**
It doesn't, and it can't be measured this way. `customer_id` in this schema is
issued *per order*, not per person; `customer_unique_id` is the durable key. Any
frequency analysis keyed on `customer_id` returns exactly 1.00 orders per
customer and answers nothing. `queries/06` ships both the literal query and the
version that actually addresses the business need.

**Q7 — "Find dormant sellers for re-engagement."**
All 3,095 sellers have fulfilled at least one order. Zero rows. The query is
correct; the cohort is empty. I included a verification query alongside it so
the empty result can be distinguished from a silently broken join — that
distinction is the whole difference between a finding and a bug.

**Q12 — "Which states have the worst delivery satisfaction?"**
The brief expected a clear North/Northeast penalty. Actual spread is 4.19 to
3.61 — 0.58 points on a 5-point scale, most states packed between 3.9 and 4.2.
Both extremes are also tiny samples (AP n=67, RR n=46) against SP's 41,690, so
a mean ranking surfaces noise. Delivery *time* by state is the metric that would
actually support a partner conversation.

**Q13 — "Target customers who never review."**
768 of 99,441 buyers, a 99.2% review rate. The campaign's ceiling is under 800
reviews. Meanwhile **58,256 of 99,224 reviews (58.7%) have a star rating and no
written comment** — a far larger and more valuable population to target, since
written feedback is what actually drives discoverability. Recommended re-scope.

---

## Techniques used

Window functions (`SUM() OVER (PARTITION BY … ORDER BY …)` for running totals,
`ROW_NUMBER()` for median), CTEs for multi-stage aggregation, anti-joins
(`LEFT JOIN … IS NULL`) for absence questions, correlated subqueries against
derived sets, `DATEDIFF` / `DATE_FORMAT` for duration and seasonality.

Three patterns worth calling out, because they are where this kind of analysis
usually goes wrong:

- **`COUNT(DISTINCT order_id)`, not `COUNT(*)`,** after joining `orders` to
  `order_items`. An order with three items from one seller would otherwise
  triple-count.
- **MySQL has no `MEDIAN()`.** `ROW_NUMBER()` plus
  `FLOOR((n+1)/2), FLOOR((n+2)/2)` handles odd and even counts in one pass.
- **`DATE_FORMAT('%Y-%m')`, not `MONTH()`,** for seasonality — grouping on month
  number folds November 2016, 2017 and 2018 into one bucket and erases the trend.

---

## Known limitations

Disclosed rather than buried, because these bound how far the conclusions carry:

- **`payment_value` is order-level.** Joining it out to line items attributes the
  full order value to each item, overstating revenue for categories that appear
  in mixed baskets. Category *ranking* is stable; absolute figures are inflated.
  `order_items.price` is the correct base when precision matters.
- **610 products have no category** (1,698 joined rows). Excluded from
  category-level reporting and flagged in the relevant queries.
- **Q10's zero result is partly structural.** The dataset is assembled from
  transactional history, so unsold inventory could not appear in it regardless.
  This should be re-run against a live catalogue before concluding anything.
- **Thin samples at the extremes.** Several category and state rankings are
  driven by fewer than 50 observations. `review_count` is included in those
  outputs specifically so the reader can see it.

---

## Reproducing this

```bash
mysql -u root -p < amazon.sql          # load the database
mysql -u root -p amazon < queries/01_orders_by_seller_state.sql
```

Written for MySQL 8.0+ (window functions and CTEs are required). Results in
`results/` were generated from the same queries and can be diffed against a
fresh run.

---

**Suresh Deuja** · [LinkedIn](https://www.linkedin.com/in/suresh-deuja-209305391) · [GitHub](https://github.com/suresh211)
