-- Завдання 2.8 і 2.9
-- Перевірка JOIN із клієнтами та погодою

WITH orders_dedup AS (
  SELECT *,
    ROW_NUMBER() OVER (
      PARTITION BY order_id
      ORDER BY order_datetime
    ) AS rn
  FROM `yizhaporuch-final-project.yizha_poruch.orders`
),

orders_clean AS (
  SELECT
    o.order_id,
    o.customer_id,
    o.order_datetime,
    r.city
  FROM orders_dedup o
  JOIN `yizhaporuch-final-project.yizha_poruch.restaurants` r
    ON o.restaurant_id = r.restaurant_id
  WHERE o.rn = 1
    AND o.distance_km > 0
    AND o.distance_km <= 50
    AND (
      o.delivery_time_min IS NULL
      OR o.delivery_time_min BETWEEN 0 AND 300
    )
),

customers_dedup AS (
  SELECT customer_id,
    ROW_NUMBER() OVER (
      PARTITION BY customer_id
      ORDER BY signup_date
    ) AS rn
  FROM `yizhaporuch-final-project.yizha_poruch.customers`
),

customers_clean AS (
  SELECT customer_id
  FROM customers_dedup
  WHERE rn = 1
),

join_checks AS (

  -- 2.8. Кількість очищених замовлень
  SELECT
    '01_orders_clean' AS check_name,
    COUNT(*) AS row_count
  FROM orders_clean

  UNION ALL

  -- JOIN із сирою customers
  SELECT
    '02_raw_customers_join',
    COUNT(*)
  FROM orders_clean o
  JOIN `yizhaporuch-final-project.yizha_poruch.customers` c
    ON o.customer_id = c.customer_id

  UNION ALL

  -- JOIN з очищеною customers
  SELECT
    '03_clean_customers_join',
    COUNT(*)
  FROM orders_clean o
  JOIN customers_clean c
    ON o.customer_id = c.customer_id

  UNION ALL

  -- 2.9. INNER JOIN із погодою
  SELECT
    '04_weather_inner_join',
    COUNT(*)
  FROM orders_clean o
  INNER JOIN `yizhaporuch-final-project.yizha_poruch.weather_daily` w
    ON o.city = w.city
   AND DATE(o.order_datetime) = w.date

  UNION ALL

  -- LEFT JOIN із погодою
  SELECT
    '05_weather_left_join',
    COUNT(*)
  FROM orders_clean o
  LEFT JOIN `yizhaporuch-final-project.yizha_poruch.weather_daily` w
    ON o.city = w.city
   AND DATE(o.order_datetime) = w.date

  UNION ALL

  -- Замовлення без відповідної погоди
  SELECT
    '06_orders_without_weather',
    COUNT(*)
  FROM orders_clean o
  LEFT JOIN `yizhaporuch-final-project.yizha_poruch.weather_daily` w
    ON o.city = w.city
   AND DATE(o.order_datetime) = w.date
  WHERE w.date IS NULL
)

SELECT *
FROM join_checks
ORDER BY check_name;
