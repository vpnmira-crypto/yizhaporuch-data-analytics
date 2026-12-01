-- Завдання 2.10
-- Аналіз факторів тривалості доставки

WITH dedup AS (
  SELECT *,
    ROW_NUMBER() OVER (
      PARTITION BY order_id
      ORDER BY order_datetime
    ) AS rn
  FROM `yizhaporuch-final-project.yizha_poruch.orders`
),

delivery_data AS (
  SELECT
    o.order_id,
    o.order_datetime,
    o.distance_km,
    o.delivery_time_min,
    o.promised_time_min,
    c.vehicle_type,
    w.condition,

    DATE_DIFF(
      DATE(o.order_datetime),
      c.hire_date,
      DAY
    ) AS experience_days

  FROM dedup o

  JOIN `yizhaporuch-final-project.yizha_poruch.restaurants` r
    ON o.restaurant_id = r.restaurant_id

  LEFT JOIN `yizhaporuch-final-project.yizha_poruch.couriers` c
    ON o.courier_id = c.courier_id

  LEFT JOIN `yizhaporuch-final-project.yizha_poruch.weather_daily` w
    ON r.city = w.city
    AND DATE(o.order_datetime) = w.date

  WHERE o.rn = 1
    AND o.status = 'delivered'
    AND o.distance_km > 0
    AND o.distance_km <= 50
    AND o.delivery_time_min BETWEEN 0 AND 300
    AND o.promised_time_min IS NOT NULL
),

segments AS (
  SELECT
    s.breakdown,
    s.segment,
    d.delivery_time_min,

    IF(
      d.delivery_time_min > d.promised_time_min,
      1, 0
    ) AS is_late

  FROM delivery_data d

  CROSS JOIN UNNEST([

    -- Погода і транспорт
    STRUCT(
      'weather_vehicle' AS breakdown,
      CONCAT(
        COALESCE(d.condition, 'unknown'),
        ' / ',
        COALESCE(d.vehicle_type, 'unknown')
      ) AS segment
    ),

    -- Година замовлення
    STRUCT(
      'hour',
      FORMAT(
        '%02d:00',
        EXTRACT(HOUR FROM d.order_datetime)
      )
    ),

    -- Відстань
    STRUCT(
      'distance',
      CASE
        WHEN d.distance_km < 2 THEN '0-<2 km'
        WHEN d.distance_km < 4 THEN '2-<4 km'
        WHEN d.distance_km < 6 THEN '4-<6 km'
        ELSE '6+ km'
      END
    ),

    -- Досвід кур'єра
    STRUCT(
      'courier_experience',
      CASE
        WHEN d.experience_days IS NULL THEN 'unknown'
        WHEN d.experience_days < 0 THEN 'invalid_date'
        WHEN d.experience_days < 60 THEN '0-59 days'
        WHEN d.experience_days <= 180 THEN '60-180 days'
        ELSE '181+ days'
      END
    )

  ]) AS s
)

SELECT
  breakdown,
  segment,

  COUNT(*) AS delivered_orders,

  ROUND(
    AVG(delivery_time_min), 2
  ) AS avg_delivery_min,

  ROUND(
    100 * AVG(is_late), 2
  ) AS late_rate_pct

FROM segments

GROUP BY breakdown, segment

ORDER BY breakdown, segment;
