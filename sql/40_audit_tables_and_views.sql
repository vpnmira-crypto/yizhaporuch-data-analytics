
-- ================================================
-- Перевірка наявності всіх таблиць проєкту
-- 9 початкових таблиць + 2 очищені VIEW
-- ================================================

WITH expected AS (

  SELECT 'orders' AS table_name, 'BASE TABLE' AS expected_type
  UNION ALL SELECT 'customers', 'BASE TABLE'
  UNION ALL SELECT 'restaurants', 'BASE TABLE'
  UNION ALL SELECT 'couriers', 'BASE TABLE'
  UNION ALL SELECT 'cities', 'BASE TABLE'
  UNION ALL SELECT 'weather_daily', 'BASE TABLE'
  UNION ALL SELECT 'marketing_spend', 'BASE TABLE'
  UNION ALL SELECT 'ab_test_sessions', 'BASE TABLE'
  UNION ALL SELECT 'new_orders', 'BASE TABLE'

  UNION ALL SELECT 'vw_orders_clean', 'VIEW'
  UNION ALL SELECT 'vw_customers_clean', 'VIEW'

)

SELECT

  e.table_name,
  e.expected_type,

  COALESCE(
    t.table_type,
    'NOT FOUND'
  ) AS actual_type,

  CASE
    WHEN t.table_name IS NULL THEN 'MISSING'
    WHEN t.table_type = e.expected_type THEN 'OK'
    ELSE 'CHECK TYPE'
  END AS check_result

FROM expected e

LEFT JOIN
  `yizhaporuch-final-project.yizha_poruch.INFORMATION_SCHEMA.TABLES` t
  ON e.table_name = t.table_name

ORDER BY e.table_name;
