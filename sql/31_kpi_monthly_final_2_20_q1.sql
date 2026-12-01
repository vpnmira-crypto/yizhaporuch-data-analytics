-- =====================================================
-- ЗАПИТ №31
-- Завдання 2.20 — Ключове питання 1
--
-- Як змінювалися замовлення, GMV, дохід сервісу
-- та середній чек у 2024–2025 роках?
-- Чи спостерігається сезонність?
--
-- Використовуємо очищення через CTE.
-- Сирі таблиці залишаються без змін.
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

-- КРОК 2. Створюємо очищені замовлення
orders_clean AS (
  SELECT
    d.* EXCEPT(rn),

    r.city,

    DATE(d.order_datetime) AS order_date,

    LOWER(TRIM(d.payment_method)) AS payment_clean,

    ABS(d.discount_uah) AS discount_clean,

    -- Дохід сервісу лише для доставлених замовлень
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

-- КРОК 3. Розраховуємо показники за місяцями
monthly_kpi AS (
  SELECT

    DATE_TRUNC(order_date, MONTH) AS month,

    -- Усі замовлення
    COUNT(*) AS total_orders,

    -- Доставлені замовлення
    COUNTIF(status = 'delivered') AS delivered_orders,

    -- Скасовані замовлення
    COUNTIF(status = 'cancelled') AS cancelled_orders,

    -- GMV лише доставлених замовлень
    SUM(
      IF(status = 'delivered', total_uah, 0)
    ) AS gmv_uah,

    -- Дохід сервісу
    SUM(
      IF(status = 'delivered', platform_revenue, 0)
    ) AS platform_revenue_uah

  FROM orders_clean

  WHERE order_date BETWEEN DATE '2024-01-01'
                       AND DATE '2025-12-31'

  GROUP BY 1
),

-- КРОК 4. Порівнюємо з тим самим місяцем
-- попереднього року
monthly_comparison AS (
  SELECT
    *,

    LAG(delivered_orders, 12) OVER (
      ORDER BY month
    ) AS orders_previous_year,

    LAG(gmv_uah, 12) OVER (
      ORDER BY month
    ) AS gmv_previous_year

  FROM monthly_kpi
)

-- КРОК 5. Фінальні показники для бізнесу
SELECT

  month,

  EXTRACT(YEAR FROM month) AS year,

  EXTRACT(MONTH FROM month) AS month_number,

  total_orders,

  delivered_orders,

  cancelled_orders,

  -- Частка скасувань, %
  ROUND(
    SAFE_DIVIDE(cancelled_orders, total_orders) * 100,
    2
  ) AS cancel_rate_pct,

  -- Оборот
  ROUND(gmv_uah, 2) AS gmv_uah,

  -- Середній чек
  ROUND(
    SAFE_DIVIDE(gmv_uah, delivered_orders),
    2
  ) AS aov_uah,

  -- Дохід сервісу
  ROUND(
    platform_revenue_uah,
    2
  ) AS platform_revenue_uah,

  -- Зміна кількості доставлених замовлень
  -- до того самого місяця попереднього року, %
  ROUND(
    SAFE_DIVIDE(
      delivered_orders - orders_previous_year,
      orders_previous_year
    ) * 100,
    2
  ) AS orders_yoy_pct,

  -- Зміна GMV до попереднього року, %
  ROUND(
    SAFE_DIVIDE(
      gmv_uah - gmv_previous_year,
      gmv_previous_year
    ) * 100,
    2
  ) AS gmv_yoy_pct

FROM monthly_comparison

ORDER BY month;

-- =====================================================
-- ВИСНОВОК — КЛЮЧОВЕ ПИТАННЯ №1
--
-- У 2025 році GMV зріс на 60,82%, а кількість
-- доставлених замовлень — на 61,03% порівняно
-- з 2024 роком.
--
-- Середній чек майже не змінився:
-- з 600,49 грн до 599,71 грн (-0,13%).
--
-- Найвищий місячний GMV в обох роках
-- спостерігався у грудні, що вказує
-- на можливу сезонність.
--
-- Бізнес-висновок:
-- Зростання обороту забезпечене переважно
-- збільшенням кількості замовлень,
-- а не підвищенням середнього чека.
--
-- Примітка: фінансові показники потребують
-- остаточного підтвердження після перевірки
-- 6 арифметичних невідповідностей у даних.
-- =====================================================

