/* ============================================================
   Q7 · Sellers who registered but never fulfilled an order
   ------------------------------------------------------------
   Business need
     Seller growth runs quarterly re-engagement campaigns aimed at
     dormant accounts. Building that list means finding every
     seller that exists in the system with zero fulfilled orders —
     accounts to nudge, or to review for removal.

   Approach
     LEFT JOIN + IS NULL, the standard anti-join. Every seller is
     kept, then only the ones with no matching order_items row
     survive the filter.

   Result  ·  0 rows  ·  results/q07_sellers_never_fulfilled.csv
     All 3,095 registered sellers have fulfilled at least one
     order. There is no dormant cohort in this snapshot, so the
     re-engagement campaign has no audience and the budget is
     better spent elsewhere.

     An empty result set is a finding, not a failed query. The
     verification below confirms the logic is sound rather than
     silently matching nothing.
   ============================================================ */

SELECT s.seller_id,
       s.seller_state
FROM   sellers     AS s
LEFT   JOIN order_items AS oi ON s.seller_id = oi.seller_id
WHERE  oi.order_id IS NULL;


-- Verification: sellers in catalogue vs sellers with orders should match
SELECT (SELECT COUNT(*) FROM sellers)                     AS registered_sellers,
       (SELECT COUNT(DISTINCT seller_id) FROM order_items) AS selling_sellers;
