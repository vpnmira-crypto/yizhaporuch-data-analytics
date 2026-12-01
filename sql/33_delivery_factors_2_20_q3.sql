-- =====================================================
-- ЗАПИТ №33
-- Завдання 2.20 — Ключове питання №3
--
-- Що впливає на час доставки та частку запізнень?
--
-- Аналізуємо:
-- 1. Погоду та транспорт кур'єра
-- 2. Годину замовлення
-- 3. Відстань доставки
-- 4. Досвід кур'єра
--
-- Період: 2024–2025
-- Сирі таблиці залишаємо без змін.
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

    -- Ознака запізнення
    CASE
      WHEN d.status = 'delivered'
       AND d.delivery_time_min IS NOT NULL
       AND d.promised_time_min IS NOT NULL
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


-- КРОК 3. Готуємо погоду без повторення ключів
-- Один запис на місто та дату
weather_clean AS (

  SELECT
    city,
    date,
    ANY_VALUE(condition) AS weather_condition

  FROM `yizhaporuch-final-project.yizha_poruch.weather_daily`

  GROUP BY city, date

),


-- КРОК 4. Приєднуємо погоду та інформацію про кур'єра
delivery_data AS (

  SELECT
    o.order_id,
    o.order_datetime,
    o.order_date,

    o.distance_km,
    o.delivery_time_min,
    o.promised_time_min,
    o.is_late,

    -- Погода
    COALESCE(
      w.weather_condition,
      'no_weather'
    ) AS weather_condition,

    -- Транспорт
    COALESCE(
      c.vehicle_type,
      'unknown'
    ) AS vehicle_type,

    -- Година замовлення
    EXTRACT(
      HOUR FROM o.order_datetime
    ) AS order_hour,

    -- Досвід кур'єра на дату замовлення
    DATE_DIFF(
      o.order_date,
      c.hire_date,
      DAY
    ) AS courier_experience_days

  FROM orders_clean o

  LEFT JOIN weather_clean w
    ON o.city = w.city
   AND o.order_date = w.date

  LEFT JOIN
    `yizhaporuch-final-project.yizha_poruch.couriers` c

    ON o.courier_id = c.courier_id

  WHERE o.status = 'delivered'

    AND o.order_date BETWEEN DATE '2024-01-01'
                         AND DATE '2025-12-31'

),


-- КРОК 5. Створюємо групи для аналізу
prepared AS (

  SELECT
    *,

    -- Групи відстані
    CASE
      WHEN distance_km < 2 THEN '0-2 km'
      WHEN distance_km < 4 THEN '2-4 km'
      WHEN distance_km < 6 THEN '4-6 km'
      ELSE '6+ km'
    END AS distance_group,

    -- Групи досвіду кур'єрів
    CASE
      WHEN courier_experience_days IS NULL
        OR courier_experience_days < 0
        THEN 'unknown'

      WHEN courier_experience_days < 60
        THEN 'under 60 days'

      WHEN courier_experience_days <= 180
        THEN '60-180 days'

      ELSE 'over 180 days'

    END AS experience_group

  FROM delivery_data

),


-- КРОК 6. Об'єднуємо всі чотири види аналізу
segments AS (

  -- Погода × транспорт
  SELECT
    'weather_vehicle' AS segment_type,
    weather_condition AS segment_value,
    vehicle_type AS segment_detail,

    delivery_time_min,
    promised_time_min,
    is_late

  FROM prepared

  UNION ALL

  -- Година замовлення
  SELECT
    'order_hour',
    FORMAT('%02d:00', order_hour),
    CAST(NULL AS STRING),

    delivery_time_min,
    promised_time_min,
    is_late

  FROM prepared

  UNION ALL

  -- Відстань
  SELECT
    'distance_group',
    distance_group,
    CAST(NULL AS STRING),

    delivery_time_min,
    promised_time_min,
    is_late

  FROM prepared

  UNION ALL

  -- Досвід кур'єра
  SELECT
    'courier_experience',
    experience_group,
    CAST(NULL AS STRING),

    delivery_time_min,
    promised_time_min,
    is_late

  FROM prepared

),


-- КРОК 7. Розраховуємо показники
segment_stats AS (

  SELECT
    segment_type,
    segment_value,
    segment_detail,

    -- Кількість доставлених замовлень
    COUNT(*) AS delivered_orders,

    -- Кількість замовлень з відомим часом
    COUNTIF(is_late IS NOT NULL) AS orders_with_time,

    -- Середній фактичний час доставки
    ROUND(
      AVG(delivery_time_min),
      2
    ) AS avg_delivery_time_min,

    -- Кількість запізнень
    COUNTIF(is_late = 1) AS late_orders,

    -- Частка запізнень серед замовлень,
    -- для яких можна визначити запізнення
    ROUND(
      SAFE_DIVIDE(
        COUNTIF(is_late = 1),
        COUNTIF(is_late IS NOT NULL)
      ) * 100,
      2
    ) AS late_share_pct,

    -- Середня тривалість запізнення
    -- тільки серед замовлень із запізненням
    ROUND(
      AVG(
        IF(
          is_late = 1,
          delivery_time_min - promised_time_min,
          NULL
        )
      ),
      2
    ) AS avg_lateness_min

  FROM segments

  GROUP BY
    segment_type,
    segment_value,
    segment_detail

)


-- КРОК 8. Фінальна таблиця
SELECT

  segment_type,
  segment_value,
  segment_detail,

  delivered_orders,
  orders_with_time,

  avg_delivery_time_min,

  late_orders,
  late_share_pct,

  avg_lateness_min

FROM segment_stats

ORDER BY
  CASE segment_type
    WHEN 'weather_vehicle' THEN 1
    WHEN 'order_hour' THEN 2
    WHEN 'distance_group' THEN 3
    WHEN 'courier_experience' THEN 4
  END,

  segment_value,
  segment_detail;


-- =====================================================
-- ВИСНОВОК — КЛЮЧОВЕ ПИТАННЯ №3
--
-- Загальна частка запізнень становить 28,86%
-- серед 52 655 доставлених замовлень.
--
-- Найпроблемніша комбінація — велосипед у сніг:
-- 48,69 хв середнього часу доставки та
-- 71,78% запізнень.
--
-- Для доставок від 6 км середній час становить
-- 53,84 хв, а частка запізнень — 36,08%.
--
-- Нові кур'єри (досвід до 60 днів) запізнюються
-- у 45,71% випадків, а досвідчені
-- (понад 180 днів) — у 25,29%.
--
-- Найвища частка запізнень за годинами:
-- 12:00 — 39,33%; 20:00 — 39,08%.
--
-- Бізнес-висновок:
-- Погана погода, велика відстань, години
-- підвищеного навантаження та малий досвід
-- кур'єрів пов'язані з ризиком запізнення.
--
-- Рекомендація:
-- Переглянути розподіл транспорту у сніг,
-- прогноз часу для далеких доставок та
-- підтримку нових кур'єрів.
--
-- Обмеження:
-- Аналіз показує зв'язки, а не доведену
-- причинність. Години потребують перевірки
-- часової зони перед операційними рішеннями.
-- =====================================================

