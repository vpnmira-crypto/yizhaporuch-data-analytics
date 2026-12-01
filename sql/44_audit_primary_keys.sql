WITH all_keys AS (

  SELECT
    'orders' AS table_name,
    NULLIF(TRIM(CAST(order_id AS STRING)), '') AS key_value
  FROM `yizhaporuch-final-project.yizha_poruch.orders`

  UNION ALL

  SELECT
    'customers',
    NULLIF(TRIM(CAST(customer_id AS STRING)), '')
  FROM `yizhaporuch-final-project.yizha_poruch.customers`

  UNION ALL

  SELECT
    'restaurants',
    NULLIF(TRIM(CAST(restaurant_id AS STRING)), '')
  FROM `yizhaporuch-final-project.yizha_poruch.restaurants`

  UNION ALL

  SELECT
    'couriers',
    NULLIF(TRIM(CAST(courier_id AS STRING)), '')
  FROM `yizhaporuch-final-project.yizha_poruch.couriers`

  UNION ALL

  SELECT
    'cities',
    NULLIF(TRIM(city), '')
  FROM `yizhaporuch-final-project.yizha_poruch.cities`

  UNION ALL

  SELECT
    'weather_daily',
    CONCAT(
      NULLIF(TRIM(city), ''),
      '|',
      CAST(`date` AS STRING)
    )
  FROM `yizhaporuch-final-project.yizha_poruch.weather_daily`

  UNION ALL

  SELECT
    'marketing_spend',
    CONCAT(
      CAST(`month` AS STRING),
      '|',
      NULLIF(TRIM(city), ''),
      '|',
      NULLIF(TRIM(channel), '')
    )
  FROM `yizhaporuch-final-project.yizha_poruch.marketing_spend`

  UNION ALL

  SELECT
    'ab_test_sessions',
    NULLIF(TRIM(CAST(session_id AS STRING)), '')
  FROM `yizhaporuch-final-project.yizha_poruch.ab_test_sessions`

  UNION ALL

  SELECT
    'new_orders',
    NULLIF(TRIM(CAST(order_id AS STRING)), '')
  FROM `yizhaporuch-final-project.yizha_poruch.new_orders`

  UNION ALL

  SELECT
    'vw_orders_clean',
    NULLIF(TRIM(CAST(order_id AS STRING)), '')
  FROM `yizhaporuch-final-project.yizha_poruch.vw_orders_clean`

  UNION ALL

  SELECT
    'vw_customers_clean',
    NULLIF(TRIM(CAST(customer_id AS STRING)), '')
  FROM `yizhaporuch-final-project.yizha_poruch.vw_customers_clean`

)

SELECT
  table_name,
  COUNT(*) AS total_rows,
  COUNT(DISTINCT key_value) AS unique_keys,
  COUNTIF(key_value IS NULL) AS missing_keys,

  COUNT(key_value)
    - COUNT(DISTINCT key_value) AS duplicate_extra_rows,

  CASE
    WHEN COUNTIF(key_value IS NULL) = 0
      AND COUNT(*) = COUNT(DISTINCT key_value)
    THEN 'OK'
    ELSE 'CHECK'
  END AS check_result

FROM all_keys
GROUP BY table_name
ORDER BY table_name;