/* ============================================================
   Q11 · Sellers performing above the platform average
   ------------------------------------------------------------
   Business need
     Seller success is assembling the invite list for the platform
     "Top Seller" badge. Only sellers above the platform average
     qualify, and the team also needs to know what above-average
     means numerically so the bar can be defended.

   Approach
     A CTE computes each seller's order count once; the outer query
     compares each seller against the average of that same derived
     set. Without the CTE the aggregation would run twice.

   Distribution note
     The mean is heavily skewed by a handful of very large sellers:
     platform mean is 32.31 orders but the median seller has just 6.
     So "above average" is a top-slice bar, not a middle one — only
     19.1% of sellers clear it, and those that do average 138.91
     orders each.

     If the badge is meant to reward the top performers, the mean is
     the right threshold. If it is meant to reward "better than
     typical", the median (6 orders) is fairer and would qualify
     1,354 sellers instead of 590. Worth confirming intent with the
     team before the list ships.

   Result  ·  590 sellers qualify of 3,095 (19.1%)
     results/q11_sellers_above_average.csv (top 50 kept)
   ============================================================ */

WITH seller_orders AS (
    SELECT seller_id,
           COUNT(DISTINCT order_id) AS order_count
    FROM   order_items
    GROUP  BY seller_id
)
SELECT seller_id,
       order_count
FROM   seller_orders
WHERE  order_count > (SELECT AVG(order_count) FROM seller_orders)
ORDER  BY order_count DESC;


-- Context for the threshold conversation
WITH seller_orders AS (
    SELECT seller_id, COUNT(DISTINCT order_id) AS order_count
    FROM   order_items
    GROUP  BY seller_id
)
SELECT COUNT(*)                                              AS total_sellers,
       ROUND(AVG(order_count), 2)                            AS platform_mean,
       SUM(order_count > (SELECT AVG(order_count) FROM seller_orders)) AS above_mean
FROM   seller_orders;
