-- =====================================================
-- ЗАПИТ №36
-- Завдання 2.20 — Ключове питання №6
--
-- Чи працюють промокоди?
-- Як вони пов'язані із середнім чеком
-- та повторними замовленнями?
--
-- Період: 2024–2025
--
-- 1. Аналіз за промокодами
-- 2. Порівняння з no_promo
-- 3. Повторні замовлення після WELCOME20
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


-- КРОК 3. Нормалізуємо назви промокодів
orders_prepared AS (

  SELECT
    *,

    COALESCE(
      NULLIF(UPPER(TRIM(promo_code)), ''),
      'no_promo'
    ) AS promo_group

  FROM orders_clean

  WHERE order_date BETWEEN DATE '2024-01-01'
                       AND DATE '2025-12-31'

),


-- КРОК 4. Розраховуємо показники промокодів
promo_stats AS (

  SELECT
    promo_group,

    -- Усі замовлення, включно зі скасованими
    COUNT(*) AS total_orders,

    COUNTIF(status = 'delivered') AS delivered_orders,

    COUNTIF(status = 'cancelled') AS cancelled_orders,

    COUNT(DISTINCT IF(
      status = 'delivered',
      customer_id,
      NULL
    )) AS customers_delivered,

    -- Середня вартість їжі до знижки
    AVG(IF(
      status = 'delivered',
      subtotal_uah,
      NULL
    )) AS avg_subtotal_uah,

    -- Середній оплачений чек
    AVG(IF(
      status = 'delivered',
      total_uah,
      NULL
    )) AS aov_uah,

    -- Загальна сума застосованих знижок
    SUM(IF(
      status = 'delivered',
      discount_clean,
      0
    )) AS total_discounts_uah,

    -- GMV доставлених замовлень
    SUM(IF(
      status = 'delivered',
      total_uah,
      0
    )) AS gmv_uah,

    -- Дохід сервісу
    SUM(IF(
      status = 'delivered',
      platform_revenue,
      0
    )) AS platform_revenue_uah

  FROM orders_prepared

  GROUP BY promo_group

),


-- КРОК 5. Базове значення без промокоду
no_promo_baseline AS (

  SELECT
    avg_subtotal_uah,
    aov_uah

  FROM promo_stats

  WHERE promo_group = 'no_promo'

),


-- КРОК 6. Визначаємо перше успішне використання
-- WELCOME20 для кожного клієнта
welcome_first AS (

  SELECT
    customer_id,

    order_id AS welcome_order_id,

    order_datetime AS welcome_order_datetime

  FROM orders_prepared

  WHERE promo_group = 'WELCOME20'
    AND status = 'delivered'
    AND customer_id IS NOT NULL

  QUALIFY ROW_NUMBER() OVER (
    PARTITION BY customer_id
    ORDER BY order_datetime, order_id
  ) = 1

),


-- КРОК 7. Шукаємо замовлення ПІСЛЯ WELCOME20
-- Наступне замовлення може бути доставленим
-- або скасованим.
welcome_followup AS (

  SELECT
    w.customer_id,

    COUNT(f.order_id) AS future_orders,

    COUNTIF(
      f.status = 'delivered'
    ) AS future_delivered_orders

  FROM welcome_first w

  LEFT JOIN orders_prepared f
    ON w.customer_id = f.customer_id

   AND (
     f.order_datetime > w.welcome_order_datetime

     OR (
       f.order_datetime = w.welcome_order_datetime
       AND f.order_id > w.welcome_order_id
     )
   )

  GROUP BY w.customer_id

),


-- КРОК 8. Розраховуємо повторні замовлення
welcome_summary AS (

  SELECT

    -- Клієнти з успішним WELCOME20
    COUNT(*) AS welcome_customers,

    -- Зробили хоча б одне наступне замовлення
    COUNTIF(
      future_orders > 0
    ) AS repeat_customers_any,

    -- Мали хоча б одну наступну доставку
    COUNTIF(
      future_delivered_orders > 0
    ) AS repeat_customers_delivered,

    -- Частка з будь-яким наступним замовленням
    SAFE_DIVIDE(
      COUNTIF(future_orders > 0),
      COUNT(*)
    ) * 100 AS repeat_rate_any_pct,

    -- Частка з наступним доставленим замовленням
    SAFE_DIVIDE(
      COUNTIF(future_delivered_orders > 0),
      COUNT(*)
    ) * 100 AS repeat_rate_delivered_pct

  FROM welcome_followup

)


-- КРОК 9. Фінальна таблиця для бізнесу
SELECT

  p.promo_group,

  p.total_orders,
  p.delivered_orders,
  p.cancelled_orders,
  p.customers_delivered,

  -- Середня вартість їжі
  ROUND(
    p.avg_subtotal_uah,
    2
  ) AS avg_subtotal_uah,

  -- Середній оплачений чек
  ROUND(
    p.aov_uah,
    2
  ) AS aov_uah,

  -- Різниця вартості їжі відносно no_promo
  ROUND(
    p.avg_subtotal_uah - b.avg_subtotal_uah,
    2
  ) AS subtotal_diff_vs_no_promo_uah,

  ROUND(
    SAFE_DIVIDE(
      p.avg_subtotal_uah - b.avg_subtotal_uah,
      b.avg_subtotal_uah
    ) * 100,
    2
  ) AS subtotal_diff_vs_no_promo_pct,

  -- Загальна сума знижок
  ROUND(
    p.total_discounts_uah,
    2
  ) AS total_discounts_uah,

  -- GMV
  ROUND(
    p.gmv_uah,
    2
  ) AS gmv_uah,

  -- Дохід сервісу
  ROUND(
    p.platform_revenue_uah,
    2
  ) AS platform_revenue_uah,

  -- Показники повторних замовлень
  -- заповнюємо лише в рядку WELCOME20

  IF(
    p.promo_group = 'WELCOME20',
    w.welcome_customers,
    NULL
  ) AS welcome_customers,

  IF(
    p.promo_group = 'WELCOME20',
    w.repeat_customers_any,
    NULL
  ) AS repeat_customers_any,

  IF(
    p.promo_group = 'WELCOME20',
    w.repeat_customers_delivered,
    NULL
  ) AS repeat_customers_delivered,

  IF(
    p.promo_group = 'WELCOME20',
    ROUND(w.repeat_rate_any_pct, 2),
    NULL
  ) AS repeat_rate_any_pct,

  IF(
    p.promo_group = 'WELCOME20',
    ROUND(w.repeat_rate_delivered_pct, 2),
    NULL
  ) AS repeat_rate_delivered_pct

FROM promo_stats p

CROSS JOIN no_promo_baseline b

CROSS JOIN welcome_summary w

ORDER BY
  CASE
    WHEN p.promo_group = 'no_promo' THEN 2
    ELSE 1
  END,

  p.platform_revenue_uah DESC;



-- =====================================================
-- ВИСНОВОК — КЛЮЧОВЕ ПИТАННЯ №6
--
-- Замовлення з промокодом FRIDAY15 мають
-- найвищу середню вартість їжі до знижки:
-- 623,74 грн, що на 6,39% більше,
-- ніж замовлення без промокоду.
--
-- Водночас фактично оплачений середній чек
-- (AOV) для всіх промокодів нижчий, ніж
-- без промокоду (610,45 грн).
--
-- Для WELCOME20 AOV становить 520,43 грн.
-- Загальна сума знижок WELCOME20 — 355 840 грн.
--
-- Із 3 472 клієнтів, які скористалися
-- WELCOME20 та отримали доставку,
-- 2 480 (71,43%) зробили хоча б одне
-- наступне замовлення.
--
-- Бізнес-висновок:
-- Промокоди пов'язані з вищою вартістю їжі
-- до знижки, але нижчим оплаченим чеком;
-- після WELCOME20 повторно замовили 71,43%
-- клієнтів.
--
-- Рекомендація:
-- Оцінити ефективність промоакцій з
-- урахуванням витрат на знижки та доходу
-- сервісу, а не тільки кількості замовлень.
--
-- Обмеження:
-- Причинний вплив промокодів не доведено.
-- Період повторних замовлень обмежений
-- кінцем 2025 року.
-- Вартість безкоштовної доставки за FREEDEL
-- окремо не розрахована.
-- Фінансові суми ще потребують перевірки
-- 6 арифметичних невідповідностей.
-- =====================================================

