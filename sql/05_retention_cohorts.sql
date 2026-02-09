-- ---------------------------------------
-- 1. Assign each user to a cohort week
-- ---------------------------------------
CREATE OR REPLACE VIEW user_cohorts AS
SELECT
  user_pk,
  DATE_TRUNC('week', first_seen_ts)::date AS cohort_week
FROM users;


-- ---------------------------------------
-- 2. Weekly activity per user
-- ---------------------------------------
CREATE OR REPLACE VIEW user_weekly_activity AS
SELECT
  user_pk,
  DATE_TRUNC('week', event_ts)::date AS activity_week
FROM events
GROUP BY 1, 2;


-- ---------------------------------------
-- 3. Retention counts: cohort x week number
-- ---------------------------------------
CREATE OR REPLACE VIEW retention_weekly AS
WITH base AS (
  SELECT
    c.user_pk,
    c.cohort_week,
    a.activity_week,
    ((a.activity_week - c.cohort_week) / 7)::int AS week_number
  FROM user_cohorts c
  JOIN user_weekly_activity a
    ON a.user_pk = c.user_pk
)
SELECT
  cohort_week,
  week_number,
  COUNT(DISTINCT user_pk) AS active_users
FROM base
WHERE week_number BETWEEN 0 AND 8
GROUP BY 1, 2
ORDER BY 1, 2;


-- ---------------------------------------
-- 4. Normalize to get retention rates
-- ---------------------------------------
CREATE OR REPLACE VIEW retention_weekly_rates AS
WITH w0 AS (
  SELECT
    cohort_week,
    active_users AS cohort_size
  FROM retention_weekly
  WHERE week_number = 0
)
SELECT
  r.cohort_week,
  r.week_number,
  r.active_users,
  w0.cohort_size,
  (r.active_users::float / NULLIF(w0.cohort_size, 0)) AS retention_rate
FROM retention_weekly r
JOIN w0 USING (cohort_week)
ORDER BY 1, 2;