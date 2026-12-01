-- =====================================================
-- ЗАПИТ №35
-- Завдання 2.20 — Ключове питання №5
--
-- Які канали залучення приводять найцінніших
-- клієнтів і скільки коштує один клієнт?
--
-- Період аналізу: 2024–2025
--
-- 1. Кількість клієнтів
-- 2. Замовлення на клієнта
-- 3. GMV на клієнта
-- 4. Дохід сервісу на клієнта
-- 5. Вартість залучення (CAC)
-- 6. Порівняння доходу нового клієнта з CAC
--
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

    LOWER(TRIM(d.payment_method)) AS payment_clean,

    ABS(d.discount_uah) AS discount_clean,

    -- Дохід сервісу тільки від доставлених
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

  JOIN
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


-- КРОК 3. Видаляємо дублікати клієнтів
customers_dedup AS (

  SELECT
    *,

    ROW_NUMBER() OVER (
      PARTITION BY customer_id
      ORDER BY signup_date
    ) AS rn

  FROM `yizhaporuch-final-project.yizha_poruch.customers`

),


-- КРОК 4. Очищуємо дані клієнтів
customers_clean AS (

  SELECT * EXCEPT(rn) REPLACE (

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

    CASE
      WHEN age BETWEEN 16 AND 90 THEN age
      ELSE NULL
    END AS age,

    COALESCE(
      NULLIF(TRIM(gender), ''),
      'unknown'
    ) AS gender,

    LOWER(
      TRIM(acquisition_channel)
    ) AS acquisition_channel

  )

  FROM customers_dedup

  WHERE rn = 1

),


-- КРОК 5. Розраховуємо цінність кожного клієнта
-- LEFT JOIN зберігає навіть клієнтів без замовлень
customer_value AS (

  SELECT

    c.customer_id,
    c.acquisition_channel,
    c.signup_date,

    -- Усі замовлення, включно зі скасованими
    COUNT(o.order_id) AS total_orders,

    -- Тільки доставлені
    COUNTIF(
      o.status = 'delivered'
    ) AS delivered_orders,

    -- GMV тільки доставлених
    SUM(
      IF(o.status = 'delivered', o.total_uah, 0)
    ) AS gmv_uah,

    -- Дохід сервісу
    SUM(
      IF(
        o.status = 'delivered',
        o.platform_revenue,
        0
      )
    ) AS revenue_uah

  FROM customers_clean c

  LEFT JOIN orders_clean o
    ON c.customer_id = o.customer_id
   AND o.order_date BETWEEN DATE '2024-01-01'
                        AND DATE '2025-12-31'

  GROUP BY
    c.customer_id,
    c.acquisition_channel,
    c.signup_date

),


-- КРОК 6. Підсумовуємо дані за каналами
channel_stats AS (

  SELECT

    acquisition_channel,

    -- Усі зареєстровані клієнти каналу
    COUNT(*) AS customers_total,

    -- Нові клієнти, зареєстровані у 2024–2025
    COUNTIF(
      signup_date BETWEEN DATE '2024-01-01'
                      AND DATE '2025-12-31'
    ) AS new_customers,

    -- Замовлення та гроші всіх клієнтів каналу
    SUM(total_orders) AS total_orders,
    SUM(delivered_orders) AS delivered_orders,
    SUM(gmv_uah) AS gmv_uah,
    SUM(revenue_uah) AS revenue_uah,

    -- Окремо цінність нових клієнтів 2024–2025
    SUM(
      IF(
        signup_date BETWEEN DATE '2024-01-01'
                        AND DATE '2025-12-31',
        revenue_uah,
        0
      )
    ) AS new_customers_revenue_uah

  FROM customer_value

  GROUP BY acquisition_channel

),


-- КРОК 7. Маркетингові витрати за 2024–2025
-- Спочатку агрегуємо витрати за каналом.
-- Не з'єднуємо витрати напряму із замовленнями,
-- щоб не помножити їх після JOIN.
marketing_costs AS (

  SELECT

    LOWER(TRIM(channel)) AS acquisition_channel,

    SUM(spend_uah) AS marketing_spend_uah

  FROM
    `yizhaporuch-final-project.yizha_poruch.marketing_spend`

  WHERE month BETWEEN DATE '2024-01-01'
                  AND DATE '2025-12-31'

  GROUP BY acquisition_channel

),


-- КРОК 8. Об'єднуємо клієнтів і маркетинг
channel_results AS (

  SELECT

    c.*,

    m.marketing_spend_uah,

    -- CAC = витрати / нові клієнти
    -- Якщо витрати відсутні, результат NULL
    SAFE_DIVIDE(
      m.marketing_spend_uah,
      c.new_customers
    ) AS cac_uah,

    -- Дохід на нового клієнта з когорти 2024–2025
    SAFE_DIVIDE(
      c.new_customers_revenue_uah,
      c.new_customers
    ) AS revenue_per_new_customer_uah

  FROM channel_stats c

  LEFT JOIN marketing_costs m
    ON c.acquisition_channel = m.acquisition_channel

)


-- КРОК 9. Фінальна таблиця для бізнесу
SELECT

  acquisition_channel,

  customers_total,
  new_customers,

  total_orders,
  delivered_orders,

  -- Кількість замовлень на клієнта
  ROUND(
    SAFE_DIVIDE(total_orders, customers_total),
    2
  ) AS orders_per_customer,

  -- GMV на клієнта
  ROUND(
    SAFE_DIVIDE(gmv_uah, customers_total),
    2
  ) AS gmv_per_customer_uah,

  -- Дохід сервісу на клієнта
  ROUND(
    SAFE_DIVIDE(revenue_uah, customers_total),
    2
  ) AS revenue_per_customer_uah,

  -- Загальні маркетингові витрати каналу
  ROUND(
    marketing_spend_uah,
    2
  ) AS marketing_spend_uah,

  -- CAC за 2024–2025
  ROUND(
    cac_uah,
    2
  ) AS cac_uah,

  -- Дохід на нового клієнта з когорти 2024–2025
  ROUND(
    revenue_per_new_customer_uah,
    2
  ) AS revenue_per_new_customer_uah,

  -- Співвідношення доходу нового клієнта до CAC
  ROUND(
    SAFE_DIVIDE(
      revenue_per_new_customer_uah,
      cac_uah
    ),
    2
  ) AS revenue_to_cac_ratio,

  -- Різниця доходу нового клієнта та CAC
  -- Це НЕ чистий прибуток.
  ROUND(
    revenue_per_new_customer_uah - cac_uah,
    2
  ) AS revenue_minus_cac_uah

FROM channel_results

ORDER BY
  revenue_per_new_customer_uah DESC,
  acquisition_channel;

-- =====================================================
-- ВИСНОВОК — КЛЮЧОВЕ ПИТАННЯ №5
--
-- Найцінніших нових клієнтів за доходом сервісу
-- приводить Referral: 1 551,38 грн на клієнта.
--
-- Referral має найнижчий розрахований CAC
-- серед каналів із відомими витратами:
-- 100 грн, співвідношення Revenue/CAC = 15,51.
--
-- Найменш ефективний за Revenue/CAC — TikTok:
-- дохід на нового клієнта 364,84 грн,
-- CAC 413,77 грн, Revenue/CAC = 0,88.
--
-- Для Organic CAC не визначено через
-- відсутність даних про маркетингові витрати.
--
-- Бізнес-висновок:
-- Referral має найкраще співвідношення
-- доходу нового клієнта до CAC (15,51),
-- тоді як TikTok має найнижче (0,88).
--
-- Рекомендація:
-- Перевірити ефективність витрат TikTok
-- та розглянути розвиток Referral після
-- додаткового аналізу клієнтських когорт.
--
-- Обмеження:
-- CAC розраховано на реєстрацію.
-- Дохід за 2024-2025 роки не є повним LTV.
-- Revenue/CAC не є показником прибутковості.
-- Є невідповідності в деталізації витрат,
-- а також 6 невирішених помилок сум замовлень.
-- =====================================================

