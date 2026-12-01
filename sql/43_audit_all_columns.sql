
-- ==============================================
-- SQL №43
-- Аудит усіх назв і типів колонок
-- у дев'яти початкових таблицях
--
-- Дані не змінюємо.
-- ==============================================

SELECT
  table_name,

  ordinal_position AS column_number,

  column_name,

  data_type,

  is_nullable,

  COUNT(*) OVER (
    PARTITION BY table_name
  ) AS total_columns_in_table

FROM
  `yizhaporuch-final-project.yizha_poruch.INFORMATION_SCHEMA.COLUMNS`

WHERE table_name IN (
  'orders',
  'customers',
  'restaurants',
  'couriers',
  'cities',
  'weather_daily',
  'marketing_spend',
  'ab_test_sessions',
  'new_orders'
)

ORDER BY
  table_name,
  ordinal_position;
