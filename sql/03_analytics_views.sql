-- ----------------------------
-- Daily KPIs: DAU, sessions, purchases, revenue
-- ----------------------------
CREATE OR REPLACE VIEW kpi_daily AS
SELECT
  DATE(e.event_ts) AS day,
  COUNT(DISTINCT e.user_pk) AS dau,
  COUNT(DISTINCT e.session_pk) AS sessions,
  COUNT(*) FILTER (WHERE e.event_name = 'purchase') AS purchases,
  COALESCE(SUM(p.amount_usd), 0) AS revenue_usd
FROM events e
LEFT JOIN purchases p
  ON p.event_id = e.event_id
GROUP BY 1
ORDER BY 1;

-- ----------------------------
-- Daily user funnel counts (user did step at least once that day)
-- ----------------------------
CREATE OR REPLACE VIEW funnel_daily_users AS
WITH per_user_day AS (
  SELECT
    DATE(event_ts) AS day,
    user_pk,
    MAX((event_name = 'page_view')::int) AS did_page_view,
    MAX((event_name = 'product_view')::int) AS did_product_view,
    MAX((event_name = 'add_to_cart')::int) AS did_add_to_cart,
    MAX((event_name = 'purchase')::int) AS did_purchase
  FROM events
  GROUP BY 1, 2
)
SELECT
  day,
  SUM(did_page_view) AS users_page_view,
  SUM(did_product_view) AS users_product_view,
  SUM(did_add_to_cart) AS users_add_to_cart,
  SUM(did_purchase) AS users_purchase
FROM per_user_day
GROUP BY 1
ORDER BY 1;

-- ----------------------------
-- Daily funnel conversion rates
-- ----------------------------
CREATE OR REPLACE VIEW funnel_daily_rates AS
SELECT
  day,
  users_page_view,
  users_product_view,
  users_add_to_cart,
  users_purchase,
  CASE WHEN users_page_view > 0
    THEN users_product_view::float / users_page_view END AS pv_to_prod_rate,
  CASE WHEN users_product_view > 0
    THEN users_add_to_cart::float / users_product_view END AS prod_to_cart_rate,
  CASE WHEN users_add_to_cart > 0
    THEN users_purchase::float / users_add_to_cart END AS cart_to_purchase_rate
FROM funnel_daily_users
ORDER BY 1;