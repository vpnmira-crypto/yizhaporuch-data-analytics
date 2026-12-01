-- Завдання 2.3
-- Решта перевірок якості даних

WITH checks AS (

  -- 1. Діапазон дат замовлень
  SELECT
    'orders_date_range' AS check_name,
    CONCAT(
      CAST(MIN(DATE(order_datetime)) AS STRING),
      ' — ',
      CAST(MAX(DATE(order_datetime)) AS STRING)
    ) AS result
  FROM `yizhaporuch-final-project.yizha_poruch.orders`

  UNION ALL

  -- 2. Мінімальна та максимальна сума
  SELECT
    'total_uah_range',
    CONCAT(
      CAST(MIN(total_uah) AS STRING),
      ' — ',
      CAST(MAX(total_uah) AS STRING)
    )
  FROM `yizhaporuch-final-project.yizha_poruch.orders`

  UNION ALL

  -- 3. Відстань доставки
  SELECT
    'distance_km_range',
    CONCAT(
      CAST(MIN(distance_km) AS STRING),
      ' — ',
      CAST(MAX(distance_km) AS STRING)
    )
  FROM `yizhaporuch-final-project.yizha_poruch.orders`

  UNION ALL

  -- 4. Час доставки
  SELECT
    'delivery_time_range',
    CONCAT(
      CAST(MIN(delivery_time_min) AS STRING),
      ' — ',
      CAST(MAX(delivery_time_min) AS STRING)
    )
  FROM `yizhaporuch-final-project.yizha_poruch.orders`

  UNION ALL

  -- 5. Вік клієнтів
  SELECT
    'customer_age_range',
    CONCAT(
      CAST(MIN(age) AS STRING),
      ' — ',
      CAST(MAX(age) AS STRING)
    )
  FROM `yizhaporuch-final-project.yizha_poruch.customers`

  UNION ALL

  -- 6. Неможливі значення
  SELECT
    'invalid_distance',
    CAST(COUNTIF(distance_km <= 0 OR distance_km > 50) AS STRING)
  FROM `yizhaporuch-final-project.yizha_poruch.orders`

  UNION ALL

  SELECT
    'invalid_delivery_time',
    CAST(COUNTIF(delivery_time_min < 0
      OR delivery_time_min > 300) AS STRING)
  FROM `yizhaporuch-final-project.yizha_poruch.orders`

  UNION ALL

  SELECT
    'negative_discounts',
    CAST(COUNTIF(discount_uah < 0) AS STRING)
  FROM `yizhaporuch-final-project.yizha_poruch.orders`

  UNION ALL

  SELECT
    'invalid_customer_age',
    CAST(COUNTIF(age < 16 OR age > 90) AS STRING)
  FROM `yizhaporuch-final-project.yizha_poruch.customers`

  UNION ALL

  -- 7. Помилки в сумах
  SELECT
    'incorrect_order_totals',
    CAST(COUNTIF(
      ABS(total_uah -
        (subtotal_uah - discount_uah + delivery_fee_uah)
      ) > 0.01
    ) AS STRING)
  FROM `yizhaporuch-final-project.yizha_poruch.orders`

  UNION ALL

  -- 8. Замовлення без погодних даних
  SELECT
    'orders_without_weather',
    CAST(COUNT(*) AS STRING)
  FROM `yizhaporuch-final-project.yizha_poruch.orders` o
  LEFT JOIN `yizhaporuch-final-project.yizha_poruch.restaurants` r
    ON o.restaurant_id = r.restaurant_id
  WHERE r.restaurant_id IS NULL
     OR NOT EXISTS (
       SELECT 1
       FROM `yizhaporuch-final-project.yizha_poruch.weather_daily` w
       WHERE w.city = r.city
         AND w.date = DATE(o.order_datetime)
     )
)

-- Об'єднуємо результати всіх перевірок
SELECT
  'quality_check' AS category,
  check_name,
  result
FROM checks

UNION ALL

-- Унікальні способи оплати
SELECT
  'payment_method',
  COALESCE(payment_method, 'NULL'),
  CAST(COUNT(*) AS STRING)
FROM `yizhaporuch-final-project.yizha_poruch.orders`
GROUP BY payment_method

UNION ALL

-- Унікальні назви міст клієнтів
SELECT
  'customer_city',
  COALESCE(city, 'NULL'),
  CAST(COUNT(*) AS STRING)
FROM `yizhaporuch-final-project.yizha_poruch.customers`
GROUP BY city

ORDER BY category, check_name;
