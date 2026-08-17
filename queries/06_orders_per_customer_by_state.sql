/* ============================================================
   Q6 · Order frequency per customer, broken down by state
   ------------------------------------------------------------
   Business need
     Regional marketing is planning state-level campaigns. They
     want to know how order frequency varies by customer location,
     so low-frequency states get acquisition offers and
     high-frequency states get loyalty perks.

   Approach
     Group on state and customer to get one row per customer,
     nested inside their state.

   Finding that changes the brief
     Every customer_id in this dataset maps to exactly one order,
     so orders-per-customer is 1.00 in all 27 states. The reason is
     schema design: customer_id is issued per order, while
     customer_unique_id is the durable person-level key.

     This means the question as literally asked cannot show
     frequency variation. The state-level aggregate below is the
     version that actually answers the business need, and repeat
     behaviour must be measured on customer_unique_id instead —
     see the second query.

   Result  ·  27 states  ·  results/q06_orders_per_customer_by_state.csv
     SP 41,746  |  RJ 12,852  |  MG 11,635  (volume, not frequency)
   ============================================================ */

-- As asked: one row per customer, within state
SELECT c.customer_state,
       c.customer_id,
       COUNT(o.order_id) AS total_orders
FROM   customers AS c
JOIN   orders    AS o ON c.customer_id = o.customer_id
GROUP  BY c.customer_state, c.customer_id
ORDER  BY c.customer_state, total_orders DESC;


-- Decision-ready version: true repeat behaviour by state
SELECT c.customer_state,
       COUNT(DISTINCT c.customer_unique_id) AS unique_customers,
       COUNT(o.order_id)                    AS total_orders,
       ROUND(COUNT(o.order_id)
             / COUNT(DISTINCT c.customer_unique_id), 3) AS orders_per_customer
FROM   customers AS c
JOIN   orders    AS o ON c.customer_id = o.customer_id
GROUP  BY c.customer_state
ORDER  BY total_orders DESC;
