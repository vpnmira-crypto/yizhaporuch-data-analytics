-- =============================================================
-- SQL №39. Підготовка двох VIEW для Tableau (BigQuery Standard SQL)
-- Джерело: завдання 2.4, 3.1 та чекліст фінального проєкту
--
-- Цей скрипт створює/оновлює лише два VIEW.
-- Вихідні таблиці orders і customers залишаються незмінними.
-- Виконуйте скрипт у BigQuery цілком, потім перевірте результат.
-- =============================================================

-- КРОК 1. Очищені замовлення
CREATE OR REPLACE VIEW `yizhaporuch-final-project.yizha_poruch.vw_orders_clean` AS
WITH dedup AS (
  SELECT
    *,
    ROW_NUMBER() OVER (
      PARTITION BY order_id
      ORDER BY order_datetime
    ) AS rn
  FROM `yizhaporuch-final-project.yizha_poruch.orders`
)
SELECT
  d.* EXCEPT(rn),
  r.city,
  DATE(d.order_datetime) AS order_date,
  LOWER(TRIM(d.payment_method)) AS payment_clean,
  ABS(d.discount_uah) AS discount_clean,

  CASE
    WHEN d.status = 'delivered' THEN
      d.subtotal_uah * r.commission_rate
      + d.delivery_fee_uah
      - ABS(d.discount_uah)
  END AS platform_revenue,

  CASE
    WHEN d.status = 'delivered'
      AND d.delivery_time_min IS NOT NULL
    THEN IF(d.delivery_time_min > d.promised_time_min, 1, 0)
  END AS is_late

FROM dedup AS d
JOIN `yizhaporuch-final-project.yizha_poruch.restaurants` AS r
  ON d.restaurant_id = r.restaurant_id
WHERE d.rn = 1
  AND d.distance_km > 0
  AND d.distance_km <= 50
  AND (
    d.delivery_time_min IS NULL
    OR d.delivery_time_min BETWEEN 0 AND 300
  );


-- КРОК 2. Очищені клієнти
CREATE OR REPLACE VIEW `yizhaporuch-final-project.yizha_poruch.vw_customers_clean` AS
WITH customers_dedup AS (
  SELECT
    *,
    ROW_NUMBER() OVER (
      PARTITION BY customer_id
      ORDER BY signup_date
    ) AS rn
  FROM `yizhaporuch-final-project.yizha_poruch.customers`
)
SELECT * EXCEPT(rn) REPLACE (
  CASE
    WHEN LOWER(TRIM(city)) IN ('kyiv', 'kiev') THEN 'Kyiv'
    WHEN LOWER(TRIM(city)) IN ('dnipro', 'dnepr') THEN 'Dnipro'
    WHEN LOWER(TRIM(city)) IN ('kharkiv', 'kharkov') THEN 'Kharkiv'
    WHEN LOWER(TRIM(city)) IN ('lviv', 'lvov') THEN 'Lviv'
    WHEN LOWER(TRIM(city)) IN ('odesa', 'odessa') THEN 'Odesa'
    ELSE TRIM(city)
  END AS city,

  CASE
    WHEN age BETWEEN 16 AND 90 THEN age
    ELSE NULL
  END AS age,

  COALESCE(NULLIF(TRIM(gender), ''), 'unknown') AS gender
)
FROM customers_dedup
WHERE rn = 1;


-- КРОК 3. Контроль кількості рядків, унікальності та KPI.
-- Результат: один рядок, який можна зберегти для перевірки.
SELECT
  (SELECT COUNT(*)
   FROM `yizhaporuch-final-project.yizha_poruch.vw_orders_clean`)
    AS orders_clean_rows,

  (SELECT COUNT(DISTINCT order_id)
   FROM `yizhaporuch-final-project.yizha_poruch.vw_orders_clean`)
    AS unique_orders,

  (SELECT COUNT(*)
   FROM `yizhaporuch-final-project.yizha_poruch.vw_customers_clean`)
    AS customers_clean_rows,

  (SELECT COUNT(DISTINCT customer_id)
   FROM `yizhaporuch-final-project.yizha_poruch.vw_customers_clean`)
    AS unique_customers,

  (SELECT COUNTIF(status = 'delivered')
   FROM `yizhaporuch-final-project.yizha_poruch.vw_orders_clean`)
    AS delivered_orders,

  (SELECT COUNTIF(status = 'cancelled')
   FROM `yizhaporuch-final-project.yizha_poruch.vw_orders_clean`)
    AS cancelled_orders,

  (SELECT ROUND(SUM(IF(status = 'delivered', total_uah, 0)), 2)
   FROM `yizhaporuch-final-project.yizha_poruch.vw_orders_clean`)
    AS gmv_uah,

  (SELECT ROUND(SUM(platform_revenue), 2)
   FROM `yizhaporuch-final-project.yizha_poruch.vw_orders_clean`)
    AS platform_revenue_uah;