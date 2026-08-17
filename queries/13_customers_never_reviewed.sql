/* ============================================================
   Q13 · Buyers who never left a review
   ------------------------------------------------------------
   Business need
     Post-purchase engagement wants to grow review volume — more
     reviews mean better discoverability and stronger buyer trust.
     Step one is isolating customers who purchase but never review,
     so they can be targeted with reminders and in-app nudges.

   Approach
     Inner join customers to their orders, then anti-join reviews:
     LEFT JOIN order_reviews and keep only rows where no review
     attached. DISTINCT collapses customers with several unreviewed
     orders to a single target.

   Result  ·  768 customers  ·  results/q13_customers_never_reviewed.csv (50 kept)
     768 of 99,441 buyers left no review — a 99.2% review rate,
     which is extraordinarily high and worth stating plainly: the
     engagement problem this campaign was scoped to solve is
     largely already solved. The realistic upside is under 800
     additional reviews.

     The real gap is review *depth*, not review *coverage*: 58,256
     of 99,224 reviews (58.7%) carry a star rating but no written
     comment. That is where the discoverability and trust benefit
     actually sits, and it is a far larger addressable population
     than the 768 non-reviewers. I would recommend re-scoping the
     campaign toward prompting written feedback.
   ============================================================ */

SELECT DISTINCT c.customer_id
FROM   customers     AS c
JOIN   orders        AS o ON c.customer_id = o.customer_id
LEFT   JOIN order_reviews AS r ON o.order_id = r.order_id
WHERE  r.review_id IS NULL;
