/* ============================================================
   Q3 · Payment method popularity and average order value
   ------------------------------------------------------------
   Business need
     Finance and partnerships are renegotiating contracts with
     payment providers. Two facts drive that conversation: which
     method customers actually use, and whether high-value orders
     concentrate on any single method.

   Approach
     One GROUP BY answers both halves of the question — COUNT(*)
     for popularity, AVG() for value. Sorted by usage_count
     because the question leads with "used the most"; sorting by
     AOV would promote debit_card (1.5% of volume) above boleto
     and misrepresent its importance.

   Result  ·  5 payment types  ·  results/q03_payment_type_usage_and_aov.csv
     credit_card  76,795  R$163.32     <- dominant on both volume and value
     boleto       19,784  R$145.03
     voucher       5,775  R$ 65.70
     debit_card    1,529  R$142.57
     not_defined       3  R$  0.00     <- 3 rows of dirty data
   ============================================================ */

SELECT payment_type,
       COUNT(*)                      AS usage_count,
       ROUND(AVG(payment_value), 2)  AS avg_order_value
FROM   order_payments
GROUP  BY payment_type
ORDER  BY usage_count DESC;
