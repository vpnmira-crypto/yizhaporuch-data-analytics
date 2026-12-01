-- =====================================================
-- ЗАПИТ №32
-- Завдання 2.20 — Ключове питання №2
--
-- Які міста, кухні та ресторани приносять
-- сервісу «ЇжаПоруч» найбільше грошей?
--
-- Період: 2024–2025
-- Тільки доставлені замовлення для фінансових KPI.
-- Сирі таблиці не змінюємо.
-- =====================================================


-- КРОК 1. Видаляємо дублікати замовлень
WITH dedup AS (

  SELECT
    *,

    ROW_NUMBER() OVER (
      PARTITION BY order_id
      ORDER BY order_datetime
    ) AS rn

  FROM `yizhaporuch-final-project.yizha_poruch.orders`

),


-- КРОК 2. Очищуємо замовлення
orders_clean AS (

  SELECT
    d.* EXCEPT(rn),

    r.city,
    r.restaurant_name,
    r.cuisine,
    r.commission_rate,

    DATE(d.order_datetime) AS order_date,

    LOWER(TRIM(d.payment_method)) AS payment_clean,

    ABS(d.discount_uah) AS discount_clean,

    -- Дохід сервісу
    CASE
      WHEN d.status = 'delivered'
      THEN
        d.subtotal_uah * r.commission_rate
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

  INNER JOIN
    `yizhaporuch-final-project.yizha_poruch.restaurants` r

    ON d.restaurant_id = r.restaurant_id

  WHERE d.rn = 1

    AND d.distance_km > 0
    AND d.distance_km <= 50

    AND (
      d.delivery_time_min IS NULL
      OR d.delivery_time_min BETWEEN 0 AND 300
    )

),


-- КРОК 3. Беремо тільки доставлені замовлення
delivered_orders AS (

  SELECT *

  FROM orders_clean

  WHERE status = 'delivered'

    AND order_date BETWEEN DATE '2024-01-01'
                       AND DATE '2025-12-31'

),


-- КРОК 4. Загальний дохід усього сервісу
platform_totals AS (

  SELECT

    SUM(total_uah) AS total_gmv,

    SUM(platform_revenue) AS total_revenue

  FROM delivered_orders

),


-- КРОК 5. Показники за містами
city_stats AS (

  SELECT

    'city' AS segment_type,

    city,

    CAST(NULL AS STRING) AS cuisine,
    CAST(NULL AS STRING) AS restaurant_id,
    CAST(NULL AS STRING) AS restaurant_name,

    COUNT(*) AS delivered_orders,

    SUM(total_uah) AS gmv_uah,

    SUM(platform_revenue) AS platform_revenue_uah

  FROM delivered_orders

  GROUP BY city

),


-- КРОК 6. Показники за кухнями
cuisine_stats AS (

  SELECT

    'cuisine' AS segment_type,

    CAST(NULL AS STRING) AS city,

    cuisine,

    CAST(NULL AS STRING) AS restaurant_id,
    CAST(NULL AS STRING) AS restaurant_name,

    COUNT(*) AS delivered_orders,

    SUM(total_uah) AS gmv_uah,

    SUM(platform_revenue) AS platform_revenue_uah

  FROM delivered_orders

  GROUP BY cuisine

),


-- КРОК 7. Показники за ресторанами
restaurant_stats AS (

  SELECT

    'restaurant' AS segment_type,

    city,
    cuisine,

    CAST(restaurant_id AS STRING) AS restaurant_id,

    restaurant_name,

    COUNT(*) AS delivered_orders,

    SUM(total_uah) AS gmv_uah,

    SUM(platform_revenue) AS platform_revenue_uah

  FROM delivered_orders

  GROUP BY
    city,
    cuisine,
    restaurant_id,
    restaurant_name

),


-- КРОК 8. Об'єднуємо три види аналізу
all_segments AS (

  SELECT * FROM city_stats

  UNION ALL

  SELECT * FROM cuisine_stats

  UNION ALL

  SELECT * FROM restaurant_stats

),


-- КРОК 9. Створюємо рейтинги
ranked_segments AS (

  SELECT
    *,

    -- Рейтинг усередині кожного типу:
    -- міста, кухні або ресторани
    RANK() OVER (
      PARTITION BY segment_type
      ORDER BY platform_revenue_uah DESC
    ) AS revenue_rank,

    -- Рейтинг ресторанів у своєму місті
    CASE
      WHEN segment_type = 'restaurant'
      THEN RANK() OVER (
        PARTITION BY segment_type, city
        ORDER BY platform_revenue_uah DESC
      )
    END AS restaurant_rank_in_city

  FROM all_segments

)


-- КРОК 10. Фінальна таблиця для бізнесу
SELECT

  s.segment_type,

  s.city,
  s.cuisine,
  s.restaurant_id,
  s.restaurant_name,

  s.delivered_orders,

  -- GMV
  ROUND(
    s.gmv_uah,
    2
  ) AS gmv_uah,

  -- Середній чек
  ROUND(
    SAFE_DIVIDE(
      s.gmv_uah,
      s.delivered_orders
    ),
    2
  ) AS aov_uah,

  -- Дохід сервісу
  ROUND(
    s.platform_revenue_uah,
    2
  ) AS platform_revenue_uah,

  -- Частка в загальному доході сервісу, %
  ROUND(
    SAFE_DIVIDE(
      s.platform_revenue_uah,
      t.total_revenue
    ) * 100,
    2
  ) AS revenue_share_pct,

  -- Рейтинг за доходом сервісу
  s.revenue_rank,

  -- Місце ресторану у своєму місті
  s.restaurant_rank_in_city

FROM ranked_segments s

CROSS JOIN platform_totals t

ORDER BY

  CASE s.segment_type
    WHEN 'city' THEN 1
    WHEN 'cuisine' THEN 2
    WHEN 'restaurant' THEN 3
  END,

  s.revenue_rank,

  s.restaurant_name;


-- =====================================================
-- ВИСНОВОК — КЛЮЧОВЕ ПИТАННЯ №2
--
-- За 2024–2025 роки найбільший дохід сервісу
-- забезпечив Kyiv — 2 734 540,88 грн,
-- або 40,89% загального доходу платформи.
--
-- Серед кухонь лідирує Pizza:
-- 1 503 062,00 грн (22,48% доходу сервісу).
--
-- Найприбутковіший ресторан —
-- Big Patty (Kyiv), 162 862,58 грн.
--
-- Бізнес-висновок:
-- Київ є головним джерелом доходу сервісу.
-- Кухня Pizza та ресторан Big Patty
-- мають найбільший внесок у дохід
-- у своїх категоріях.
--
-- Примітка: фінансові показники потребують
-- остаточного підтвердження після перевірки
-- 6 арифметичних невідповідностей у даних.
-- =====================================================

