
-- Завдання 2.4. Очищення даних через CTE
-- Сирі таблиці залишаються без змін

WITH dedup AS (
  -- Нумеруємо повторення кожного order_id
  SELECT *,
    ROW_NUMBER() OVER (
      PARTITION BY order_id
      ORDER BY order_datetime
    ) AS rn
  FROM `yizhaporuch-final-project.yizha_poruch.orders`
),

orders_clean AS (
  SELECT
    d.* EXCEPT(rn),
    r.city,
    DATE(d.order_datetime) AS order_date,
    LOWER(TRIM(d.payment_method)) AS payment_clean,
    ABS(d.discount_uah) AS discount_clean,

    -- Дохід сервісу лише від доставлених замовлень
    CASE
      WHEN d.status = 'delivered'
      THEN d.subtotal_uah * r.commission_rate
           + d.delivery_fee_uah
           - ABS(d.discount_uah)
    END AS platform_revenue,

    -- 1 = запізнилося, 0 = вчасно
    CASE
      WHEN d.status = 'delivered'
       AND d.delivery_time_min IS NOT NULL
      THEN IF(d.delivery_time_min > d.promised_time_min, 1, 0)
    END AS is_late

  FROM dedup d
  JOIN `yizhaporuch-final-project.yizha_poruch.restaurants` r
    ON d.restaurant_id = r.restaurant_id

  WHERE d.rn = 1
    AND d.distance_km > 0
    AND d.distance_km <= 50
    AND (
      d.delivery_time_min IS NULL
      OR d.delivery_time_min BETWEEN 0 AND 300
    )
),

customers_dedup AS (
  -- Нумеруємо повторення кожного customer_id
  SELECT *,
    ROW_NUMBER() OVER (
      PARTITION BY customer_id
      ORDER BY signup_date
    ) AS rn
  FROM `yizhaporuch-final-project.yizha_poruch.customers`
),

customers_clean AS (
  SELECT * EXCEPT(rn) REPLACE (

    -- Уніфікуємо назви п'яти міст
    CASE
      WHEN LOWER(TRIM(city)) IN ('kyiv', 'kiev') THEN 'Kyiv'
      WHEN LOWER(TRIM(city)) IN ('dnipro', 'dnepr') THEN 'Dnipro'
      WHEN LOWER(TRIM(city)) IN ('kharkiv', 'kharkov') THEN 'Kharkiv'
      WHEN LOWER(TRIM(city)) IN ('lviv', 'lvov') THEN 'Lviv'
      WHEN LOWER(TRIM(city)) IN ('odesa', 'odessa') THEN 'Odesa'
      ELSE TRIM(city)
    END AS city,

    -- Некоректний вік позначаємо NULL
    CASE
      WHEN age BETWEEN 16 AND 90 THEN age
      ELSE NULL
    END AS age,

    -- Відсутню стать позначаємо unknown
    COALESCE(NULLIF(TRIM(gender), ''), 'unknown') AS gender

  )
  FROM customers_dedup
  WHERE rn = 1
)

-- Порівнюємо кількість рядків до і після очищення
SELECT
  'orders' AS table_name,
  (SELECT COUNT(*)
   FROM `yizhaporuch-final-project.yizha_poruch.orders`) AS raw_rows,
  (SELECT COUNT(*) FROM orders_clean) AS clean_rows

UNION ALL

SELECT
  'customers' AS table_name,
  (SELECT COUNT(*)
   FROM `yizhaporuch-final-project.yizha_poruch.customers`) AS raw_rows,
  (SELECT COUNT(*) FROM customers_clean) AS clean_rows;
