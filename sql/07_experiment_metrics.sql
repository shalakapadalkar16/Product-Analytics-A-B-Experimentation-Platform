CREATE OR REPLACE VIEW experiment_user_metrics AS
WITH exp AS (
  SELECT experiment_id, start_date, end_date
  FROM experiments
  WHERE experiment_id = 1
),
assigned AS (
  SELECT user_pk, variant
  FROM experiment_assignments
  WHERE experiment_id = 1
),
events_in_window AS (
  SELECT e.*
  FROM events e
  JOIN exp
    ON e.event_ts >= exp.start_date
   AND e.event_ts <  (exp.end_date + INTERVAL '1 day')
),
purchases_in_window AS (
  SELECT p.*
  FROM purchases p
  JOIN exp
    ON p.event_ts >= exp.start_date
   AND p.event_ts <  (exp.end_date + INTERVAL '1 day')
)
SELECT
  a.user_pk,
  a.variant,

  COUNT(e.event_id) AS events,
  COUNT(DISTINCT e.session_pk) AS sessions,

  MAX((e.event_name = 'add_to_cart')::int) AS did_add_to_cart,
  MAX((e.event_name = 'purchase')::int) AS did_purchase,

  COALESCE(SUM(p.amount_usd), 0) AS revenue_usd

FROM assigned a
LEFT JOIN events_in_window e
  ON e.user_pk = a.user_pk
LEFT JOIN purchases_in_window p
  ON p.user_pk = a.user_pk
GROUP BY 1, 2;