-- =====================================================
-- ЗАПИТ №34
-- Завдання 2.20 — Ключове питання №4
--
-- Як запізнення та погода пов'язані з оцінками
-- клієнтів і скасуваннями замовлень?
--
-- Аналіз:
-- 1. Оцінки вчасних і запізнілих доставок
-- 2. Оцінки за тривалістю запізнення
-- 3. Скасування та оцінки за погодою
-- 4. Причини скасування замовлень
--
-- Період: 2024–2025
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

    DATE(d.order_datetime) AS order_date,

    -- Визначаємо, чи було запізнення
    CASE
      WHEN d.status = 'delivered'
       AND d.delivery_time_min IS NOT NULL
       AND d.promised_time_min IS NOT NULL
      THEN IF(
        d.delivery_time_min > d.promised_time_min,
        1,
        0
      )
    END AS is_late,

    -- Розраховуємо тривалість запізнення
    CASE
      WHEN d.status = 'delivered'
       AND d.delivery_time_min IS NOT NULL
       AND d.promised_time_min IS NOT NULL
      THEN GREATEST(
        d.delivery_time_min - d.promised_time_min,
        0
      )
    END AS delay_minutes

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


-- КРОК 3. Готуємо погодні дані
-- Залишаємо один запис на місто та дату
weather_clean AS (

  SELECT
    city,
    date,
    condition

  FROM `yizhaporuch-final-project.yizha_poruch.weather_daily`

  QUALIFY ROW_NUMBER() OVER (
    PARTITION BY city, date
    ORDER BY condition
  ) = 1

),


-- КРОК 4. Приєднуємо погоду
-- LEFT JOIN зберігає замовлення без погоди
enriched AS (

  SELECT
    o.order_id,
    o.status,
    o.customer_rating,
    o.cancel_reason,
    o.is_late,
    o.delay_minutes,

    COALESCE(
      w.condition,
      'no_weather'
    ) AS weather_condition

  FROM orders_clean o

  LEFT JOIN weather_clean w
    ON o.city = w.city
   AND o.order_date = w.date

  WHERE o.order_date BETWEEN DATE '2024-01-01'
                         AND DATE '2025-12-31'

),


-- КРОК 5. Оцінки: вчасно / із запізненням
rating_by_lateness AS (

  SELECT
    'rating_lateness' AS segment_type,

    CASE
      WHEN is_late = 0 THEN 'on_time'
      WHEN is_late = 1 THEN 'late'
    END AS segment_value,

    COUNT(*) AS orders_count,

    COUNT(*) AS delivered_orders,

    0 AS cancelled_orders,

    -- Скільки клієнтів залишили оцінку
    COUNT(customer_rating) AS rated_orders,

    -- Середня оцінка лише серед наявних
    ROUND(
      AVG(customer_rating),
      2
    ) AS avg_rating,

    CAST(NULL AS FLOAT64) AS cancel_rate_pct

  FROM enriched

  WHERE status = 'delivered'
    AND is_late IS NOT NULL

  GROUP BY segment_value

),


-- КРОК 6. Оцінки за тривалістю запізнення
rating_by_delay AS (

  SELECT
    'rating_delay_group' AS segment_type,

    CASE
      WHEN is_late = 0
        THEN 'on_time'

      WHEN delay_minutes BETWEEN 1 AND 10
        THEN '1-10 min'

      WHEN delay_minutes BETWEEN 11 AND 20
        THEN '11-20 min'

      WHEN delay_minutes > 20
        THEN 'over 20 min'

      ELSE 'unknown'
    END AS segment_value,

    COUNT(*) AS orders_count,

    COUNT(*) AS delivered_orders,

    0 AS cancelled_orders,

    COUNT(customer_rating) AS rated_orders,

    ROUND(
      AVG(customer_rating),
      2
    ) AS avg_rating,

    CAST(NULL AS FLOAT64) AS cancel_rate_pct

  FROM enriched

  WHERE status = 'delivered'
    AND is_late IS NOT NULL

  GROUP BY segment_value

),


-- КРОК 7. Скасування та оцінки за погодою
cancellations_by_weather AS (

  SELECT
    'weather_cancellations' AS segment_type,

    weather_condition AS segment_value,

    -- Усі замовлення за цієї погоди
    COUNT(*) AS orders_count,

    COUNTIF(
      status = 'delivered'
    ) AS delivered_orders,

    COUNTIF(
      status = 'cancelled'
    ) AS cancelled_orders,

    -- Кількість оцінених доставок
    COUNTIF(
      status = 'delivered'
      AND customer_rating IS NOT NULL
    ) AS rated_orders,

    -- Середня оцінка доставлених замовлень
    ROUND(
      AVG(
        IF(
          status = 'delivered',
          customer_rating,
          NULL
        )
      ),
      2
    ) AS avg_rating,

    -- Частка скасувань, %
    ROUND(
      SAFE_DIVIDE(
        COUNTIF(status = 'cancelled'),
        COUNT(*)
      ) * 100,
      2
    ) AS cancel_rate_pct

  FROM enriched

  GROUP BY weather_condition

),


-- КРОК 8. Основні причини скасування
cancellation_reasons AS (

  SELECT
    'cancel_reason' AS segment_type,

    COALESCE(
      NULLIF(TRIM(cancel_reason), ''),
      'unknown'
    ) AS segment_value,

    COUNT(*) AS orders_count,

    0 AS delivered_orders,

    COUNT(*) AS cancelled_orders,

    0 AS rated_orders,

    CAST(NULL AS FLOAT64) AS avg_rating,

    CAST(NULL AS FLOAT64) AS cancel_rate_pct

  FROM enriched

  WHERE status = 'cancelled'

  GROUP BY segment_value

),


-- КРОК 9. Об'єднуємо чотири види аналізу
all_segments AS (

  SELECT * FROM rating_by_lateness

  UNION ALL

  SELECT * FROM rating_by_delay

  UNION ALL

  SELECT * FROM cancellations_by_weather

  UNION ALL

  SELECT * FROM cancellation_reasons

)


-- КРОК 10. Фінальна таблиця для бізнесу
SELECT

  segment_type,
  segment_value,

  orders_count,
  delivered_orders,
  cancelled_orders,

  rated_orders,
  avg_rating,

  cancel_rate_pct

FROM all_segments

ORDER BY

  CASE segment_type
    WHEN 'rating_lateness' THEN 1
    WHEN 'rating_delay_group' THEN 2
    WHEN 'weather_cancellations' THEN 3
    WHEN 'cancel_reason' THEN 4
  END,

  segment_value;
-- =====================================================
-- ВИСНОВОК — КЛЮЧОВЕ ПИТАННЯ №4
--
-- Вчасні доставки отримують середню оцінку
-- 4,51, а запізнілі — 3,35 бала.
--
-- Якщо запізнення перевищує 20 хвилин,
-- середня оцінка знижується до 2,56.
--
-- У сніг частка скасувань становить 6,50%,
-- порівняно з 3,96% за ясної погоди.
--
-- Найчастіші причини скасувань:
-- клієнт передумав — 918 замовлень;
-- довге очікування — 653 замовлення.
--
-- Бізнес-висновок:
-- Триваліші запізнення пов'язані з нижчими
-- оцінками клієнтів, а сніг — із вищою
-- часткою скасувань.
--
-- Рекомендація:
-- Покращити точність обіцяного часу доставки,
-- особливо в сніг, і зменшити довге очікування.
--
-- Обмеження:
-- Спостережувані зв'язки не доводять
-- причинно-наслідкових відносин.
-- =====================================================

