/* ============================================================
   Q5 · Average review score by product category
   ------------------------------------------------------------
   Business need
     The CX team tracks satisfaction at category level. A weak
     average usually points to one of three things: a fulfillment
     problem, a product-quality problem, or a listing that does
     not match what arrives. This ranks where to look first.

   Approach
     A review is attached to the ORDER, not the product, so the
     join has to bridge products -> order_items -> orders ->
     order_reviews before averaging.

   Interpretation caveat (important)
     review_count is included deliberately. The extreme scores sit
     on very thin samples — seguros_e_servicos averages 2.50 from
     just 2 reviews, pc_gamer 3.33 from 9. Those are noise, not
     signal. Categories with meaningful volume are the ones worth
     acting on. Any real intervention list should apply a minimum
     review threshold (e.g. HAVING COUNT(*) >= 50).

   Result  ·  73 categories  ·  results/q05_avg_review_score_by_category.csv
     Highest (thin):  cds_dvds_musicais 4.64 (n=14)
     Highest (solid): livros_interesse_geral 4.45 (n=549)
     Lowest  (thin):  seguros_e_servicos 2.50 (n=2)
     Lowest  (solid): fraldas_higiene 3.26 (n=39)
   ============================================================ */

SELECT p.product_category_name,
       ROUND(AVG(r.review_score), 2) AS avg_review_score,
       COUNT(*)                      AS review_count
FROM   products      AS p
JOIN   order_items   AS oi ON p.product_id = oi.product_id
JOIN   orders        AS o  ON oi.order_id  = o.order_id
JOIN   order_reviews AS r  ON o.order_id   = r.order_id
WHERE  p.product_category_name IS NOT NULL
GROUP  BY p.product_category_name
ORDER  BY avg_review_score DESC;
