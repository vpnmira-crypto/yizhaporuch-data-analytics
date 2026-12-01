
-- ============================================
-- АУДИТ ДАТАСЕТУ
-- Перевірка основних колонок і типів даних
-- Усі 9 таблиць
-- Сирі дані не змінюємо
-- ============================================

WITH expected AS (

  SELECT *
  FROM UNNEST([

    STRUCT('orders' AS table_name,
           'order_id' AS column_name,
           'TEXT' AS expected_type),
    ('orders', 'order_datetime', 'DATETIME'),
    ('orders', 'customer_id', 'TEXT'),
    ('orders', 'restaurant_id', 'TEXT'),
    ('orders', 'courier_id', 'TEXT'),
    ('orders', 'status', 'TEXT'),
    ('orders', 'subtotal_uah', 'NUMBER'),
    ('orders', 'discount_uah', 'NUMBER'),
    ('orders', 'total_uah', 'NUMBER'),
    ('orders', 'delivery_time_min', 'NUMBER'),

    ('customers', 'customer_id', 'TEXT'),
    ('customers', 'signup_date', 'DATE'),
    ('customers', 'acquisition_channel', 'TEXT'),

    ('restaurants', 'restaurant_id', 'TEXT'),
    ('restaurants', 'city', 'TEXT'),
    ('restaurants', 'commission_rate', 'NUMBER'),

    ('couriers', 'courier_id', 'TEXT'),
    ('couriers', 'hire_date', 'DATE'),
    ('couriers', 'vehicle_type', 'TEXT'),

    ('cities', 'city', 'TEXT'),
    ('cities', 'latitude', 'NUMBER'),
    ('cities', 'longitude', 'NUMBER'),

    ('weather_daily', 'city', 'TEXT'),
    ('weather_daily', 'date', 'DATE'),

    ('marketing_spend', 'month', 'DATE'),
    ('marketing_spend', 'channel', 'TEXT'),
    ('marketing_spend', 'spend_uah', 'NUMBER'),

    ('ab_test_sessions', 'session_id', 'TEXT'),
    ('ab_test_sessions', 'test_group', 'TEXT'),
    ('ab_test_sessions', 'converted', 'NUMBER'),
    ('ab_test_sessions', 'checkout_time_sec', 'NUMBER'),

    ('new_orders', 'order_id', 'TEXT')

  ])

)

SELECT
  e.table_name,
  e.column_name,
  e.expected_type,
  COALESCE(c.data_type, 'NOT FOUND') AS actual_type,

  CASE
    WHEN c.column_name IS NULL THEN 'MISSING'

    WHEN e.expected_type = 'TEXT'
     AND c.data_type = 'STRING' THEN 'OK'

    WHEN e.expected_type = 'DATE'
     AND c.data_type = 'DATE' THEN 'OK'

    WHEN e.expected_type = 'DATETIME'
     AND c.data_type IN ('TIMESTAMP', 'DATETIME')
      THEN 'OK'

    WHEN e.expected_type = 'NUMBER'
     AND c.data_type IN (
       'INT64', 'FLOAT64',
       'NUMERIC', 'BIGNUMERIC'
     ) THEN 'OK'

    ELSE 'CHECK TYPE'
  END AS check_result

FROM expected e

LEFT JOIN
  `yizhaporuch-final-project.yizha_poruch.INFORMATION_SCHEMA.COLUMNS` c
  ON e.table_name = c.table_name
 AND e.column_name = c.column_name

ORDER BY
  CASE
    WHEN c.column_name IS NULL THEN 0
    ELSE 1
  END,
  e.table_name,
  e.column_name;
