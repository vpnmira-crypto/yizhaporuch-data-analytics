-- =====================================================
-- ЗАПИТ №30
-- Завдання 2.19. LEAD() — наступне замовлення клієнта
--
-- Мета:
-- 1. Показати кожне замовлення клієнта.
-- 2. Знайти наступне замовлення.
-- 3. Розрахувати кількість календарних днів між ними.
-- 4. Додати канал залучення та програму лояльності.
--
-- Сирі таблиці не змінюємо.
-- =====================================================

-- КРОК 1. Видаляємо дублікати замовлень
WITH dedup AS (
  SELECT *,
    ROW_NUMBER() OVER (
      PARTITION BY order_id
      ORDER BY order_datetime
    ) AS rn

  FROM `yizhaporuch-final-project.yizha_poruch.orders`
),

-- КРОК 2. Створюємо очищену таблицю замовлень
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

    -- Ознака запізнення
    CASE
      WHEN d.status = 'delivered'
       AND d.delivery_time_min IS NOT NULL
      THEN IF(
        d.delivery_time_min > d.promised_time_min,
        1,
        0
      )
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

-- КРОК 3. Прибираємо дублікати клієнтів
customers_dedup AS (
  SELECT *,
    ROW_NUMBER() OVER (
      PARTITION BY customer_id
      ORDER BY signup_date
    ) AS rn

  FROM `yizhaporuch-final-project.yizha_poruch.customers`
),

-- КРОК 4. Очищуємо дані клієнтів
customers_clean AS (
  SELECT * EXCEPT(rn) REPLACE (

    -- Уніфікуємо назви міст
    CASE
      WHEN LOWER(TRIM(city)) IN ('kyiv', 'kiev')
        THEN 'Kyiv'
      WHEN LOWER(TRIM(city)) IN ('dnipro', 'dnepr')
        THEN 'Dnipro'
      WHEN LOWER(TRIM(city)) IN ('kharkiv', 'kharkov')
        THEN 'Kharkiv'
      WHEN LOWER(TRIM(city)) IN ('lviv', 'lvov')
        THEN 'Lviv'
      WHEN LOWER(TRIM(city)) IN ('odesa', 'odessa')
        THEN 'Odesa'
      ELSE TRIM(city)
    END AS city,

    -- Некоректний вік замінюємо на NULL
    CASE
      WHEN age BETWEEN 16 AND 90 THEN age
      ELSE NULL
    END AS age,

    -- Пропуски статі замінюємо на unknown
    COALESCE(
      NULLIF(TRIM(gender), ''),
      'unknown'
    ) AS gender

  )

  FROM customers_dedup
  WHERE rn = 1
),

-- КРОК 5. Знаходимо наступне замовлення клієнта
orders_with_next AS (
  SELECT
    o.order_id,
    o.customer_id,
    o.order_datetime,
    o.order_date,
    o.status,

    c.acquisition_channel,
    c.loyalty_member,

    -- ID наступного замовлення цього клієнта
    LEAD(o.order_id) OVER (
      PARTITION BY o.customer_id
      ORDER BY o.order_datetime, o.order_id
    ) AS next_order_id,

    -- Дата і час наступного замовлення
    LEAD(o.order_datetime) OVER (
      PARTITION BY o.customer_id
      ORDER BY o.order_datetime, o.order_id
    ) AS next_order_datetime

  FROM orders_clean o

  LEFT JOIN customers_clean c
    ON o.customer_id = c.customer_id
)

-- КРОК 6. Показуємо результат для кожного замовлення
SELECT
  order_id,
  customer_id,

  order_datetime,
  order_date,
  status,

  next_order_id,
  next_order_datetime,

  DATE(next_order_datetime) AS next_order_date,

  -- Кількість календарних днів до наступного замовлення
  DATE_DIFF(
    DATE(next_order_datetime),
    order_date,
    DAY
  ) AS days_until_next_order,

  acquisition_channel,
  loyalty_member

FROM orders_with_next

ORDER BY
  customer_id,
  order_datetime,
  order_id;
