-- Ordered funnel per session: enforce step order using first timestamps
CREATE OR REPLACE VIEW funnel_session_ordered AS
WITH s AS (
  SELECT
    session_pk,
    user_pk,
    MIN(event_ts) FILTER (WHERE event_name='page_view')    AS t_page,
    MIN(event_ts) FILTER (WHERE event_name='product_view') AS t_prod,
    MIN(event_ts) FILTER (WHERE event_name='add_to_cart')  AS t_cart,
    MIN(event_ts) FILTER (WHERE event_name='purchase')     AS t_purch
  FROM events
  GROUP BY 1, 2
),
flags AS (
  SELECT
    session_pk,
    user_pk,
    (t_page IS NOT NULL) AS did_page,
    (t_prod IS NOT NULL AND t_page IS NOT NULL AND t_prod >= t_page) AS did_prod_after_page,
    (t_cart IS NOT NULL AND t_prod IS NOT NULL AND t_cart >= t_prod) AS did_cart_after_prod,
    (t_purch IS NOT NULL AND t_cart IS NOT NULL AND t_purch >= t_cart) AS did_purch_after_cart
  FROM s
)
SELECT
  COUNT(*) FILTER (WHERE did_page) AS sessions_page,
  COUNT(*) FILTER (WHERE did_prod_after_page) AS sessions_product_view,
  COUNT(*) FILTER (WHERE did_cart_after_prod) AS sessions_add_to_cart,
  COUNT(*) FILTER (WHERE did_purch_after_cart) AS sessions_purchase,

  (COUNT(*) FILTER (WHERE did_prod_after_page))::float
    / NULLIF(COUNT(*) FILTER (WHERE did_page), 0) AS page_to_product_rate,

  (COUNT(*) FILTER (WHERE did_cart_after_prod))::float
    / NULLIF(COUNT(*) FILTER (WHERE did_prod_after_page), 0) AS product_to_cart_rate,

  (COUNT(*) FILTER (WHERE did_purch_after_cart))::float
    / NULLIF(COUNT(*) FILTER (WHERE did_cart_after_prod), 0) AS cart_to_purchase_rate
FROM flags;