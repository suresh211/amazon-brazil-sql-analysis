/* ============================================================
   Q4 · Highest-spending customer
   ------------------------------------------------------------
   Business need
     CRM is launching the platform's first premium loyalty tier.
     The first step is identifying the single highest-spending
     customer, both to onboard them personally and to define what
     a top-tier profile looks like.

   Approach
     Sum payment_value per customer, order descending, LIMIT 1.
     LIMIT 1 returns one row even on ties; if the business needs
     every tied customer, RANK() in a window function is the
     correct alternative.

   Result  ·  results/q04_top_spending_customer.csv (top 10 kept for context)
     1617b1357756262bfa56ab541c47bc16   R$13,664.08
   ============================================================ */

SELECT c.customer_id,
       ROUND(SUM(pay.payment_value), 2) AS total_spent
FROM   customers      AS c
JOIN   orders         AS o   ON c.customer_id = o.customer_id
JOIN   order_payments AS pay ON o.order_id    = pay.order_id
GROUP  BY c.customer_id
ORDER  BY total_spent DESC
LIMIT  1;
