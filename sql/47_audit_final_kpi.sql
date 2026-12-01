-- SQL №47
-- Остаточний контроль KPI перед Tableau
-- Сирі дані не змінюємо

SELECT
  COUNT(*) AS total_orders,

  COUNT(DISTINCT order_id) AS unique_orders,

  COUNTIF(status = 'delivered') AS delivered_orders,

  COUNTIF(status = 'cancelled') AS cancelled_orders,

  ROUND(
    100 * SAFE_DIVIDE(
      COUNTIF(status = 'cancelled'),
      COUNT(*)
    ), 2
  ) AS cancel_rate_pct,

  ROUND(
    SUM(
      IF(status = 'delivered', total_uah, 0)
    ), 2
  ) AS gmv_uah,

  ROUND(
    SAFE_DIVIDE(
      SUM(IF(status = 'delivered', total_uah, 0)),
      COUNTIF(status = 'delivered')
    ), 2
  ) AS aov_uah,

  ROUND(
    SUM(platform_revenue), 2
  ) AS platform_revenue_uah,

  COUNTIF(is_late = 1) AS late_orders,

  ROUND(
    100 * SAFE_DIVIDE(
      COUNTIF(is_late = 1),
      COUNTIF(status = 'delivered')
    ), 2
  ) AS late_share_pct,

  COUNT(DISTINCT customer_id) AS active_customers,

  COUNTIF(discount_uah < 0) AS negative_discounts_raw,

  COUNTIF(discount_clean < 0) AS negative_discounts_clean,

  COUNTIF(
    ROUND(
      subtotal_uah - discount_clean
      + delivery_fee_uah - total_uah,
      2
    ) != 0
  ) AS amount_mismatches,

  MIN(order_date) AS first_order_date,

  MAX(order_date) AS last_order_date

FROM
  `yizhaporuch-final-project.yizha_poruch.vw_orders_clean`;