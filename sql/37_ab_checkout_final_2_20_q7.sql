-- =====================================================
-- ЗАПИТ №37
-- Завдання 2.20 — Ключове питання №7
--
-- Чи варто запускати новий checkout
-- для всіх користувачів?
--
-- Порівнюємо:
-- 1. Кількість сесій
-- 2. Конверсію
-- 3. Середній чек
-- 4. Медіанний час оформлення
-- 5. Абсолютне та відносне зростання конверсії
--
-- Аналіз загалом і за iOS / Android / Web.
-- Сирі таблиці не змінюємо.
-- =====================================================


-- КРОК 1. Готуємо дані A/B-тесту
WITH ab_clean AS (

  SELECT
    session_id,
    customer_id,

    LOWER(TRIM(test_group)) AS test_group,

    LOWER(TRIM(device_os)) AS device_os,

    checkout_time_sec,
    converted,
    order_value_uah

  FROM
    `yizhaporuch-final-project.yizha_poruch.ab_test_sessions`

),


-- КРОК 2. Створюємо два рівні аналізу
-- overall = усі пристрої
-- device_os = окремі платформи
segments AS (

  -- Загальний A/B-тест
  SELECT
    'overall' AS segment_type,
    'all_devices' AS segment_value,

    session_id,
    test_group,
    checkout_time_sec,
    converted,
    order_value_uah

  FROM ab_clean

  UNION ALL

  -- A/B-тест окремо за пристроями
  SELECT
    'device_os' AS segment_type,

    COALESCE(
      NULLIF(device_os, ''),
      'unknown'
    ) AS segment_value,

    session_id,
    test_group,
    checkout_time_sec,
    converted,
    order_value_uah

  FROM ab_clean

),


-- КРОК 3. Розраховуємо точну медіану
-- PERCENTILE_CONT(..., 0.5) знаходить медіану.
-- PARTITION BY розділяє групи A/B та пристрої.
medians AS (

  SELECT
    *,

    PERCENTILE_CONT(
      checkout_time_sec,
      0.5
    ) OVER (
      PARTITION BY
        segment_type,
        segment_value,
        test_group
    ) AS median_checkout_sec

  FROM segments

),


-- КРОК 4. Основні показники кожної групи
group_kpi AS (

  SELECT
    segment_type,
    segment_value,
    test_group,

    -- Кількість сесій
    COUNT(*) AS sessions,

    -- Сесії, які завершилися замовленням
    COUNTIF(
      converted = 1
    ) AS converted_sessions,

    -- Конверсія у вигляді частки
    SAFE_DIVIDE(
      COUNTIF(converted = 1),
      COUNT(*)
    ) AS conversion_rate,

    -- Скільки успішних сесій мають суму замовлення
    COUNTIF(
      converted = 1
      AND order_value_uah IS NOT NULL
    ) AS orders_with_value,

    -- Середній чек успішних замовлень
    ROUND(
      AVG(
        IF(
          converted = 1,
          order_value_uah,
          NULL
        )
      ),
      2
    ) AS aov_uah,

    -- Медіанний час оформлення
    ROUND(
      ANY_VALUE(median_checkout_sec),
      2
    ) AS median_checkout_sec

  FROM medians

  GROUP BY
    segment_type,
    segment_value,
    test_group

),


-- КРОК 5. Порівнюємо treatment із control
comparison AS (

  SELECT

    t.*,

    -- Контрольна конверсія
    c.conversion_rate AS control_conversion_rate,

    -- Абсолютна різниця у відсоткових пунктах
    CASE
      WHEN t.test_group = 'treatment'
      THEN
        (t.conversion_rate - c.conversion_rate) * 100
    END AS conversion_lift_pp,

    -- Відносна зміна конверсії у відсотках
    CASE
      WHEN t.test_group = 'treatment'
      THEN
        SAFE_DIVIDE(
          t.conversion_rate - c.conversion_rate,
          c.conversion_rate
        ) * 100
    END AS relative_lift_pct

  FROM group_kpi t

  LEFT JOIN group_kpi c
    ON t.segment_type = c.segment_type
   AND t.segment_value = c.segment_value
   AND c.test_group = 'control'

)


-- КРОК 6. Фінальна таблиця
SELECT

  segment_type,
  segment_value,
  test_group,

  sessions,
  converted_sessions,

  -- Конверсія, %
  ROUND(
    conversion_rate * 100,
    2
  ) AS conversion_pct,

  -- Середній чек
  aov_uah,

  -- Кількість замовлень із відомою сумою
  orders_with_value,

  -- Медіанний час оформлення, секунди
  median_checkout_sec,

  -- Абсолютна зміна конверсії
  ROUND(
    conversion_lift_pp,
    2
  ) AS conversion_lift_pp,

  -- Відносна зміна конверсії
  ROUND(
    relative_lift_pct,
    2
  ) AS relative_lift_pct

FROM comparison

ORDER BY

  CASE segment_type
    WHEN 'overall' THEN 1
    WHEN 'device_os' THEN 2
  END,

  segment_value,

  CASE test_group
    WHEN 'control' THEN 1
    WHEN 'treatment' THEN 2
  END;



-- =====================================================
-- ВИСНОВОК — КЛЮЧОВЕ ПИТАННЯ №7
--
-- Новий checkout підвищив спостережувану
-- конверсію з 11,20% до 12,42%:
-- +1,22 відсоткового пункта (+10,89% відносно).
--
-- Медіанний час оформлення зменшився
-- з 83 до 70 секунд (-15,66%).
--
-- Середній чек знизився:
-- з 576,77 грн до 569,33 грн (-1,29%).
--
-- Найбільше покращення конверсії
-- спостерігається на iOS:
-- з 11,45% до 13,46% (+2,02 в. п.).
--
-- Бізнес-висновок:
-- Новий checkout демонструє вищу конверсію
-- і швидше оформлення замовлень, особливо
-- на iOS, але середній чек трохи нижчий.
--
-- Рекомендація:
-- Перед повним запуском перевірити
-- статистичну значущість результатів
-- та окремо оцінити ефект для кожної платформи.
--
-- Обмеження:
-- SQL показує описові результати A/B-тесту.
-- Статистична значущість ще не перевірена.
-- Остаточне рішення про запуск не прийнято.
-- =====================================================

