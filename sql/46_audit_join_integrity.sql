-- SQL №46
-- Контроль кількості рядків після JOIN
-- Сирі дані не змінюємо

WITH base AS (

  SELECT *
  FROM `yizhaporuch-final-project.yizha_poruch.vw_orders_clean`

),

join_checks AS (

  SELECT
    '01_before_join' AS check_name,
    o.order_id
  FROM base o

  UNION ALL

  SELECT
    '02_inner_join_raw_customers',
    o.order_id
  FROM base o
  INNER JOIN
    `yizhaporuch-final-project.yizha_poruch.customers` c
    ON o.customer_id = c.customer_id

  UNION ALL

  SELECT
    '03_inner_join_clean_customers',
    o.order_id
  FROM base o
  INNER JOIN
    `yizhaporuch-final-project.yizha_poruch.vw_customers_clean` c
    ON o.customer_id = c.customer_id

  UNION ALL

  SELECT
    '04_left_join_restaurants',
    o.order_id
  FROM base o
  LEFT JOIN
    `yizhaporuch-final-project.yizha_poruch.restaurants` r
    ON o.restaurant_id = r.restaurant_id

  UNION ALL

  SELECT
    '05_inner_join_couriers',
    o.order_id
  FROM base o
  INNER JOIN
    `yizhaporuch-final-project.yizha_poruch.couriers` c
    ON o.courier_id = c.courier_id

  UNION ALL

  SELECT
    '06_left_join_couriers',
    o.order_id
  FROM base o
  LEFT JOIN
    `yizhaporuch-final-project.yizha_poruch.couriers` c
    ON o.courier_id = c.courier_id

  UNION ALL

  SELECT
    '07_inner_join_weather',
    o.order_id
  FROM base o
  INNER JOIN
    `yizhaporuch-final-project.yizha_poruch.weather_daily` w
    ON o.city = w.city
    AND o.order_date = w.date

  UNION ALL

  SELECT
    '08_left_join_weather',
    o.order_id
  FROM base o
  LEFT JOIN
    `yizhaporuch-final-project.yizha_poruch.weather_daily` w
    ON o.city = w.city
    AND o.order_date = w.date

  UNION ALL

  SELECT
    '09_left_join_cities',
    o.order_id
  FROM base o
  LEFT JOIN
    `yizhaporuch-final-project.yizha_poruch.cities` c
    ON o.city = c.city

),

summary AS (

  SELECT
    check_name,
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id) AS unique_orders
  FROM join_checks
  GROUP BY check_name

),

baseline AS (

  SELECT COUNT(*) AS expected_rows
  FROM base

)

SELECT
  check_name,
  expected_rows,
  total_rows,
  unique_orders,

  total_rows - unique_orders AS duplicate_extra_rows,

  expected_rows - unique_orders AS lost_orders,

  CASE
    WHEN total_rows = expected_rows
      AND unique_orders = expected_rows
    THEN 'OK'
    ELSE 'CHECK'
  END AS check_result

FROM summary
CROSS JOIN baseline

ORDER BY check_name;