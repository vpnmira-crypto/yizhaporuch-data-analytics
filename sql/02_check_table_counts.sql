-- Завдання 2.1
-- Перевірка кількості рядків у 8 таблицях

SELECT 'customers' AS table_name, COUNT(*) AS row_count
FROM `yizhaporuch-final-project.yizha_poruch.customers`

UNION ALL

SELECT 'restaurants', COUNT(*)
FROM `yizhaporuch-final-project.yizha_poruch.restaurants`

UNION ALL

SELECT 'couriers', COUNT(*)
FROM `yizhaporuch-final-project.yizha_poruch.couriers`

UNION ALL

SELECT 'cities', COUNT(*)
FROM `yizhaporuch-final-project.yizha_poruch.cities`

UNION ALL

SELECT 'weather_daily', COUNT(*)
FROM `yizhaporuch-final-project.yizha_poruch.weather_daily`

UNION ALL

SELECT 'marketing_spend', COUNT(*)
FROM `yizhaporuch-final-project.yizha_poruch.marketing_spend`

UNION ALL

SELECT 'ab_test_sessions', COUNT(*)
FROM `yizhaporuch-final-project.yizha_poruch.ab_test_sessions`

UNION ALL

SELECT 'new_orders', COUNT(*)
FROM `yizhaporuch-final-project.yizha_poruch.new_orders`;