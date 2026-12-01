-- Завдання 2.11
-- Запізнення, оцінки клієнтів і скасування

WITH dedup AS (
  SELECT *,
    ROW_NUMBER() OVER (
      PARTITION BY order_id
      ORDER BY order_datetime
    ) AS rn
  FROM `yizhaporuch-final-project.yizha_poruch.orders`
),

base AS (
  SELECT
    o.status,
    o.customer_rating,
    o.cancel_reason,
    o.delivery_time_min,
    o.promised_time_min,
    COALESCE(w.condition, 'unknown') AS weather_condition

  FROM dedup o

  JOIN `yizhaporuch-final-project.yizha_poruch.restaurants` r
    ON o.restaurant_id = r.restaurant_id

  LEFT JOIN `yizhaporuch-final-project.yizha_poruch.weather_daily` w
    ON r.city = w.city
   AND DATE(o.order_datetime) = w.date

  WHERE o.rn = 1
    AND o.distance_km > 0
    AND o.distance_km <= 50
    AND (
      o.delivery_time_min IS NULL
      OR o.delivery_time_min BETWEEN 0 AND 300
    )
),

-- 1. Оцінки: вчасно чи із запізненням
rating_late AS (
  SELECT
    '01_rating_late' AS analysis,

    IF(
      delivery_time_min > promised_time_min,
      'late', 'on_time'
    ) AS segment,

    COUNT(*) AS orders_count,
    COUNT(customer_rating) AS rated_orders,
    ROUND(AVG(customer_rating), 2) AS avg_rating,
    CAST(NULL AS FLOAT64) AS cancel_rate_pct

  FROM base
  WHERE status = 'delivered'
    AND delivery_time_min IS NOT NULL
    AND promised_time_min IS NOT NULL

  GROUP BY segment
),

-- 2. Оцінки за розміром запізнення
rating_delay AS (
  SELECT
    '02_rating_delay' AS analysis,

    CASE
      WHEN delivery_time_min <= promised_time_min
        THEN 'on_time'
      WHEN delivery_time_min - promised_time_min <= 10
        THEN '01-10_min_late'
      WHEN delivery_time_min - promised_time_min <= 20
        THEN '11-20_min_late'
      ELSE 'over_20_min_late'
    END AS segment,

    COUNT(*) AS orders_count,
    COUNT(customer_rating) AS rated_orders,
    ROUND(AVG(customer_rating), 2) AS avg_rating,
    CAST(NULL AS FLOAT64) AS cancel_rate_pct

  FROM base
  WHERE status = 'delivered'
    AND delivery_time_min IS NOT NULL
    AND promised_time_min IS NOT NULL

  GROUP BY segment
),

-- 3. Частка скасувань за погодою
cancel_weather AS (
  SELECT
    '03_cancel_weather' AS analysis,
    weather_condition AS segment,

    COUNT(*) AS orders_count,
    CAST(NULL AS INT64) AS rated_orders,
    CAST(NULL AS FLOAT64) AS avg_rating,

    ROUND(
      100 * SAFE_DIVIDE(
        COUNTIF(status = 'cancelled'),
        COUNT(*)
      ), 2
    ) AS cancel_rate_pct

  FROM base
  GROUP BY weather_condition
),

-- 4. Рахуємо причини скасування
reason_counts AS (
  SELECT
    COALESCE(
      NULLIF(TRIM(cancel_reason), ''),
      'unknown'
    ) AS reason,

    COUNT(*) AS n

  FROM base
  WHERE status = 'cancelled'
  GROUP BY reason
),

-- Знаходимо 5 найчастіших причин
top_reasons AS (
  SELECT
    '04_top_cancel_reasons' AS analysis,
    reason AS segment,
    n AS orders_count,

    CAST(NULL AS INT64) AS rated_orders,
    CAST(NULL AS FLOAT64) AS avg_rating,
    CAST(NULL AS FLOAT64) AS cancel_rate_pct

  FROM reason_counts

  QUALIFY ROW_NUMBER() OVER (
    ORDER BY n DESC, reason
  ) <= 5
)

-- Збираємо всі результати в одну таблицю
SELECT * FROM rating_late

UNION ALL
SELECT * FROM rating_delay

UNION ALL
SELECT * FROM cancel_weather

UNION ALL
SELECT * FROM top_reasons

ORDER BY analysis, segment;
