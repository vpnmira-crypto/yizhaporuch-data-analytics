
-- =========================================
-- АУДИТ ДАТАСЕТУ: перевірка кількості рядків
-- 9 початкових таблиць
-- Дані не змінюємо
-- =========================================

WITH row_counts AS (

  SELECT 'orders' AS table_name,
         55078 AS expected_rows,
         COUNT(*) AS actual_rows
  FROM `yizhaporuch-final-project.yizha_poruch.orders`

  UNION ALL

  SELECT 'customers', 7025, COUNT(*)
  FROM `yizhaporuch-final-project.yizha_poruch.customers`

  UNION ALL

  SELECT 'restaurants', 186, COUNT(*)
  FROM `yizhaporuch-final-project.yizha_poruch.restaurants`

  UNION ALL

  SELECT 'couriers', 375, COUNT(*)
  FROM `yizhaporuch-final-project.yizha_poruch.couriers`

  UNION ALL

  SELECT 'cities', 5, COUNT(*)
  FROM `yizhaporuch-final-project.yizha_poruch.cities`

  UNION ALL

  SELECT 'weather_daily', 3798, COUNT(*)
  FROM `yizhaporuch-final-project.yizha_poruch.weather_daily`

  UNION ALL

  SELECT 'marketing_spend', 480, COUNT(*)
  FROM `yizhaporuch-final-project.yizha_poruch.marketing_spend`

  UNION ALL

  SELECT 'ab_test_sessions', 32000, COUNT(*)
  FROM `yizhaporuch-final-project.yizha_poruch.ab_test_sessions`

  UNION ALL

  SELECT 'new_orders', 300, COUNT(*)
  FROM `yizhaporuch-final-project.yizha_poruch.new_orders`

)

SELECT
  table_name,
  expected_rows,
  actual_rows,

  actual_rows - expected_rows AS difference,

  IF(
    actual_rows = expected_rows,
    'OK',
    'CHECK'
  ) AS check_result

FROM row_counts

ORDER BY table_name;
