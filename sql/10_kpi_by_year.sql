-- Завдання 2.5. KPI за 2024 і 2025 роки
-- Використовуємо очищені дані через CTE

WITH dedup AS (
  SELECT *,
    ROW_NUMBER() OVER (
      PARTITION BY order_id
      ORDER BY order_datetime
    ) AS rn
  FROM `yizhaporuch-final-project.yizha_poruch.orders`
),

orders_clean AS (
  SELECT
    d.* EXCEPT(rn),
    r.city,
    r.commission_rate,
    DATE(d.order_datetime) AS order_date,
    ABS(d.discount_uah) AS discount_clean

  FROM dedup d

  JOIN `yizhaporuch-final-project.yizha_poruch.restaurants` r
    ON d.restaurant_id = r.restaurant_id

  WHERE d.rn = 1
    AND d.distance_km > 0
    AND d.distance_km <= 50
    AND (
      d.delivery_time_min IS NULL
      OR d.delivery_time_min BETWEEN 0 AND 300
    )
),

yearly_kpi AS (
  SELECT
    EXTRACT(YEAR FROM order_date) AS year,

    COUNT(*) AS total_orders,

    COUNTIF(status = 'delivered') AS delivered_orders,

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
      SUM(
        IF(
          status = 'delivered',
          subtotal_uah * commission_rate
            + delivery_fee_uah
            - discount_clean,
          0
        )
      ), 2
    ) AS platform_revenue_uah,

    COUNT(DISTINCT customer_id) AS active_customers

  FROM orders_clean

  GROUP BY year
)

SELECT
  *,
  ROUND(
    100 * SAFE_DIVIDE(
      gmv_uah - LAG(gmv_uah) OVER (ORDER BY year),
      LAG(gmv_uah) OVER (ORDER BY year)
    ), 2
  ) AS gmv_growth_pct

FROM yearly_kpi

ORDER BY year;
