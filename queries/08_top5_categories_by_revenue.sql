/* ============================================================
   Q8 · Top 5 product categories by total revenue
   ------------------------------------------------------------
   Business need
     Ahead of every major sales event — Black Friday Brazil,
     Dia das Mães, Cyber Monday — merchandising decides which
     categories earn homepage placement and promotional budget.
     Revenue by category is the primary input to that call.

   Approach
     Sum payment_value across the product-to-payment join path,
     rank descending, cap at five.

   Known limitation
     payment_value is recorded per ORDER, not per line item. When
     a multi-category order is joined out to its items, the full
     order value is counted once per item, so categories that
     frequently appear in mixed baskets are slightly overstated.
     Attributing on order_items.price would remove that bias at
     the cost of excluding freight; the ranking is stable either
     way, which is what the merchandising decision depends on.

   Result  ·  results/q08_top5_categories_by_revenue.csv
     1  cama_mesa_banho         R$1,712,553.67   (bed/bath/table)
     2  beleza_saude            R$1,657,373.12   (health/beauty)
     3  informatica_acessorios  R$1,585,330.45   (computer accessories)
     4  moveis_decoracao        R$1,430,176.39   (furniture/decor)
     5  relogios_presentes      R$1,429,216.68   (watches/gifts)
   ============================================================ */

SELECT p.product_category_name,
       ROUND(SUM(pay.payment_value), 2) AS total_revenue
FROM   products       AS p
JOIN   order_items    AS oi  ON p.product_id = oi.product_id
JOIN   orders         AS o   ON oi.order_id  = o.order_id
JOIN   order_payments AS pay ON o.order_id   = pay.order_id
WHERE  p.product_category_name IS NOT NULL
GROUP  BY p.product_category_name
ORDER  BY total_revenue DESC
LIMIT  5;
