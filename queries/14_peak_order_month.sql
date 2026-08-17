/* ============================================================
   Q14 · Peak order month
   ------------------------------------------------------------
   Business need
     Demand forecasting needs the historical peak month. It sets
     how much warehouse capacity to reserve, how many temporary
     delivery staff to hire, and when to start marketing for the
     next peak season.

   Approach
     Truncate the purchase timestamp to year-month, count orders
     per bucket, take the busiest. DATE_FORMAT is used rather than
     MONTH() on purpose — grouping by month number alone would fold
     November 2016, 2017 and 2018 into a single bucket and hide the
     year-on-year trend the forecasting team needs.

   Result  ·  25 months  ·  results/q14_orders_by_month.csv
     Peak:  2017-11  ·  7,544 orders   (Black Friday Brazil)
     Then:  2018-01  7,269  ·  2018-03  7,211  ·  2018-04  6,939

     One caveat for the capacity conversation: the platform was
     growing fast across this window, so November 2017 is both a
     seasonal spike and a point on a rising trend. The early-2018
     months sit within ~4% of it without any seasonal event, which
     means baseline volume had nearly caught up to the old peak.
     Planning to the 2017 peak alone would under-provision.
   ============================================================ */

SELECT DATE_FORMAT(order_purchase_timestamp, '%Y-%m') AS order_month,
       COUNT(order_id)                                AS total_orders
FROM   orders
GROUP  BY order_month
ORDER  BY total_orders DESC
LIMIT  1;


-- Full monthly series, for the seasonality and trend view
SELECT DATE_FORMAT(order_purchase_timestamp, '%Y-%m') AS order_month,
       COUNT(order_id)                                AS total_orders
FROM   orders
GROUP  BY order_month
ORDER  BY order_month;
