/* ============================================================
   Q12 · Review score by delivery state
   ------------------------------------------------------------
   Business need
     Last-mile experience varies sharply across Brazil — deliveries
     into São Paulo and Rio are faster and smoother than into the
     North and Northeast. Correlating destination with satisfaction
     shows the CX team where to press logistics partners.

   Approach
     Average review score grouped by the customer's state, with
     review_count retained so thin samples are visible.

   Reading the result honestly
     The spread is narrower than the brief assumes. Scores run from
     4.19 (AP) down to 3.61 (RR) — a 0.58 band on a 5-point scale,
     with most states clustered between 3.9 and 4.2. Regional
     satisfaction is broadly consistent, so state-level review
     score is a weak lever for prioritising logistics work.

     Note also that the top state (AP, n=67) and bottom state
     (RR, n=~46) are both tiny samples, while SP alone carries
     41,690 reviews. Ranking by mean alone puts statistical noise at
     both ends of the table. Delivery time by state is the sharper
     diagnostic and is the metric I would take to the partners.

   Result  ·  27 states  ·  results/q12_states_by_avg_review.csv
     Top:    AP 4.19 (n=67)   ·  PR 4.18 (n=5,038)  ·  AM 4.18 (n=147)
     Bottom: RR 3.61          ·  AL 3.75            ·  MA 3.76
   ============================================================ */

SELECT c.customer_state,
       ROUND(AVG(r.review_score), 2) AS avg_review_score,
       COUNT(*)                      AS review_count
FROM   customers     AS c
JOIN   orders        AS o ON c.customer_id = o.customer_id
JOIN   order_reviews AS r ON o.order_id    = r.order_id
GROUP  BY c.customer_state
ORDER  BY avg_review_score DESC;
