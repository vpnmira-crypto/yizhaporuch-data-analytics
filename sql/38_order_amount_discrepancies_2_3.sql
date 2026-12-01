
-- =====================================================
-- ЗАПИТ №38
-- Фінальна перевірка якості даних
-- Завдання 2.3 — невідповідності сум замовлень
--
-- Мета:
-- 1. Знайти помилки у total_uah.
-- 2. Перевірити від'ємні знижки.
-- 3. З'ясувати, чи допомагає ABS(discount_uah).
-- 4. Перевірити, чи проблемні замовлення
--    входять до очищених даних.
--
-- Сирі таблиці НЕ змінюємо.
-- =====================================================

-- КРОК 1. Позначаємо дублікати
WITH dedup AS (

  SELECT
    *,

    ROW_NUMBER() OVER (
      PARTITION BY order_id
      ORDER BY order_datetime
    ) AS rn

  FROM
    `yizhaporuch-final-project.yizha_poruch.orders`

),

-- КРОК 2. Розраховуємо контрольні суми
amount_check AS (

  SELECT
    o.order_id,
    o.customer_id,
    o.restaurant_id,
    o.order_datetime,
    o.status,

    o.subtotal_uah,
    o.discount_uah,
    o.delivery_fee_uah,
    o.total_uah,

    o.distance_km,
    o.delivery_time_min,
    o.rn,

    -- Сума за початковою формулою
    ROUND(
      subtotal_uah
      - discount_uah
      + delivery_fee_uah,
      2
    ) AS expected_total_raw,

    -- Сума після нормалізації знижки
    ROUND(
      subtotal_uah
      - ABS(discount_uah)
      + delivery_fee_uah,
      2
    ) AS expected_total_clean,

    -- Різниця за початковою формулою
    ROUND(
      total_uah
      - (subtotal_uah
         - discount_uah
         + delivery_fee_uah),
      2
    ) AS difference_raw,

    -- Різниця після нормалізації знижки
    ROUND(
      total_uah
      - (subtotal_uah
         - ABS(discount_uah)
         + delivery_fee_uah),
      2
    ) AS difference_clean,

    -- Чи входить замовлення до orders_clean?
    CASE
      WHEN o.rn = 1
       AND o.distance_km > 0
       AND o.distance_km <= 50
       AND (
         o.delivery_time_min IS NULL
         OR o.delivery_time_min BETWEEN 0 AND 300
       )
       AND EXISTS (
         SELECT 1
         FROM
           `yizhaporuch-final-project.yizha_poruch.restaurants` r
         WHERE r.restaurant_id = o.restaurant_id
       )
      THEN 1
      ELSE 0
    END AS included_in_clean

  FROM dedup o

),

-- КРОК 3. Залишаємо проблемні записи
issues AS (

  SELECT
    *,

    -- Чи є початкова арифметична помилка?
    IF(difference_raw != 0, 1, 0)
      AS has_raw_mismatch,

    -- Чи залишається невідповідність після ABS()?
    IF(difference_clean != 0, 1, 0)
      AS has_clean_mismatch,

    -- Чи є від'ємна знижка?
    IF(discount_uah < 0, 1, 0)
      AS has_negative_discount

  FROM amount_check

  WHERE
       difference_raw != 0
    OR difference_clean != 0
    OR discount_uah < 0

)

-- КРОК 4. Виводимо результати перевірки
SELECT

  order_id,
  customer_id,
  restaurant_id,
  order_datetime,
  status,

  subtotal_uah,
  discount_uah,
  delivery_fee_uah,
  total_uah,

  expected_total_raw,
  difference_raw,

  expected_total_clean,
  difference_clean,

  has_raw_mismatch,
  has_clean_mismatch,
  has_negative_discount,

  included_in_clean,

  -- Загальна кількість початкових невідповідностей
  COUNTIF(has_raw_mismatch = 1) OVER ()
    AS total_raw_mismatches,

  -- Скільки залишиться після ABS()
  COUNTIF(has_clean_mismatch = 1) OVER ()
    AS total_clean_mismatches,

  -- Скільки записів мають від'ємну знижку
  COUNTIF(has_negative_discount = 1) OVER ()
    AS total_negative_discounts

FROM issues

ORDER BY
  order_id,
  order_datetime;


-- =====================================================
-- ВИСНОВОК — ПЕРЕВІРКА ЯКОСТІ ДАНИХ №38
--
-- Перевірено 6 замовлень з арифметичними
-- невідповідностями загальної суми.
--
-- У всіх 6 випадках discount_uah < 0.
-- Після нормалізації через ABS(discount_uah)
-- кількість невідповідностей дорівнює 0.
--
-- Усі 6 записів включені до orders_clean:
-- 5 доставлених і 1 скасоване замовлення.
--
-- GMV і дохід сервісу у попередніх запитах
-- уже розраховано коректно щодо цих записів.
--
-- Рішення:
-- Залишити сирі таблиці без змін.
-- Продовжувати використовувати
-- ABS(discount_uah) в очищених даних.
--
-- Перерахунок KPI через ці 6 записів
-- не потрібний.
-- =====================================================

