/* ============================================================
   Q2 · Cumulative revenue by product category over time
   ------------------------------------------------------------
   Business need
     The growth team wants to see how revenue accumulates within
     each category across the order timeline. Categories that hit
     their target early in a month behave differently from ones
     that only pick up at the end, and that changes when flash
     sales and push notifications should fire.

   Approach
     SUM() as a window function rather than an aggregate:
       PARTITION BY category  ->  restart the total per category
       ORDER BY timestamp     ->  accumulate in chronological order
     A window function keeps every order row visible, which a
     GROUP BY would collapse.

   Data-quality note
     610 products carry no category (NULL). PARTITION BY treats all
     NULLs as one group, and MySQL sorts NULLs first, so without the
     WHERE filter the output opens with 1,698 uncategorised rows.
     They are excluded here because a category report should not
     contain an unlabelled bucket.

   Result  ·  115,903 rows  ·  sample in results/q02_cumulative_revenue_by_category.csv
   ============================================================ */

SELECT p.product_category_name,
       o.order_purchase_timestamp,
       SUM(pay.payment_value) OVER (
           PARTITION BY p.product_category_name
           ORDER BY     o.order_purchase_timestamp
       ) AS cumulative_revenue
FROM   orders         AS o
JOIN   order_items    AS oi  ON o.order_id    = oi.order_id
JOIN   products       AS p   ON oi.product_id = p.product_id
JOIN   order_payments AS pay ON o.order_id    = pay.order_id
WHERE  p.product_category_name IS NOT NULL
ORDER  BY p.product_category_name,
          o.order_purchase_timestamp;
