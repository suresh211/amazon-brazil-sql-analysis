/* ============================================================
   Q10 · Products that have never been ordered
   ------------------------------------------------------------
   Business need
     Catalogue operations runs a quarterly clean-up of dead
     listings. Products with no orders consume search-index space,
     dilute browse pages and confuse customers. This produces the
     exact list to reprice, refresh or retire.

   Approach
     The same anti-join pattern as Q7, pointed at products.

   Result  ·  0 rows  ·  results/q10_products_never_ordered.csv
     All 32,951 catalogue products have been ordered at least once,
     so there is nothing to retire in this snapshot.

     Worth separating two different ideas: zero dead listings is a
     genuine catalogue-health signal, but it is also a property of
     how this dataset was assembled — it is built from transactional
     history, so unsold inventory would never appear in it. On a
     live production catalogue this query would almost certainly
     return rows.
   ============================================================ */

SELECT p.product_id,
       p.product_category_name
FROM   products    AS p
LEFT   JOIN order_items AS oi ON p.product_id = oi.product_id
WHERE  oi.order_id IS NULL;


-- Verification: catalogue size vs products with at least one sale
SELECT (SELECT COUNT(*) FROM products)                      AS catalogue_products,
       (SELECT COUNT(DISTINCT product_id) FROM order_items)  AS ordered_products;
