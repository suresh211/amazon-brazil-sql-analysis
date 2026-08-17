/* ============================================================
   Q9 · Median delivery time, purchase to doorstep
   ------------------------------------------------------------
   Business need
     The logistics director wants the true middle of the customer
     wait. Median is specified over mean on purpose: a tail of
     extreme delays to Brazil's remote interior would drag the
     average and make performance look worse than most customers
     actually experience.

   Approach
     MySQL 8 has no MEDIAN(). The standard workaround is to number
     the rows in order, then take the middle position:
       odd  count -> one middle row
       even count -> average of the two middle rows
     FLOOR((n+1)/2) and FLOOR((n+2)/2) resolve to the same row when
     n is odd and to the two straddling rows when n is even, so a
     single AVG() handles both cases.

   Scope
     Undelivered and cancelled orders are excluded — an order with
     no delivery date has no delivery duration to measure.

   Result  ·  results/q09_median_delivery_time.csv
     Median 10 days across 96,476 delivered orders.
     (Mean over the same set is ~12 days: the skew the director
      was right to be worried about.)
   ============================================================ */

WITH delivery AS (
    SELECT DATEDIFF(order_delivered_customer_date,
                    order_purchase_timestamp) AS delivery_days
    FROM   orders
    WHERE  order_delivered_customer_date IS NOT NULL
),
ranked AS (
    SELECT delivery_days,
           ROW_NUMBER() OVER (ORDER BY delivery_days) AS rn,
           COUNT(*)     OVER ()                       AS total_rows
    FROM   delivery
)
SELECT AVG(delivery_days) AS median_delivery_days
FROM   ranked
WHERE  rn IN (FLOOR((total_rows + 1) / 2),
              FLOOR((total_rows + 2) / 2));
