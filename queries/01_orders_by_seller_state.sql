/* ============================================================
   Q1 · Order volume by seller state
   ------------------------------------------------------------
   Business need
     The logistics team is planning its next round of regional
     fulfillment-centre investment. Before committing budget they
     need to know which states generate the most order volume on
     the seller side, so infrastructure follows real demand.

   Approach
     Join sellers to their line items and count DISTINCT orders.
     COUNT(DISTINCT ...) matters here: a single order can contain
     several items from the same seller, and counting rows would
     inflate that seller's state.

   Result  ·  23 states  ·  see results/q01_orders_by_seller_state.csv
     SP  70,188   |   MG  7,930   |   PR  7,673   |   RJ  4,353
     São Paulo handles ~9x the volume of the next state.
   ============================================================ */

SELECT s.seller_state,
       COUNT(DISTINCT oi.order_id) AS total_orders
FROM   sellers      AS s
JOIN   order_items  AS oi  ON s.seller_id = oi.seller_id
GROUP  BY s.seller_state
ORDER  BY total_orders DESC;
