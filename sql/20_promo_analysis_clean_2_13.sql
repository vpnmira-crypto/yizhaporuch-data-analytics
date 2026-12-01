-- Завдання 2.13. Аналіз промокодів
-- Запит №20
-- Використовуємо правила очищення із завдання 2.4.
-- Сирі таблиці залишаються без змін.

WITH dedup AS (

    -- Нумеруємо дублікати order_id.
    -- Найраніший запис отримує rn = 1.

    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY order_id
            ORDER BY order_datetime
        ) AS rn

    FROM `yizhaporuch-final-project.yizha_poruch.orders`
),

orders_clean AS (

    -- Застосовуємо правила очищення з 2.4.

    SELECT
        d.order_id,
        d.status,
        d.total_uah,
        d.promo_code,
        d.discount_uah,

        -- Виправляємо від'ємні знижки
        ABS(d.discount_uah) AS discount_clean

    FROM dedup d

    JOIN `yizhaporuch-final-project.yizha_poruch.restaurants` r
        ON d.restaurant_id = r.restaurant_id

    WHERE d.rn = 1

        -- Допустима відстань
        AND d.distance_km > 0
        AND d.distance_km <= 50

        -- Допустимий час доставки
        AND (
            d.delivery_time_min IS NULL
            OR d.delivery_time_min BETWEEN 0 AND 300
        )
),

promo_data AS (

    -- Групуємо замовлення за промокодами.

    SELECT
        *,

        CASE
            WHEN promo_code IS NULL
              OR TRIM(promo_code) = ''
            THEN 'NO_PROMO'
            ELSE UPPER(TRIM(promo_code))
        END AS promo_group

    FROM orders_clean
)

SELECT
    promo_group,

    -- Усі замовлення
    COUNT(*) AS total_orders,

    -- Доставлені
    COUNTIF(status = 'delivered') AS delivered_orders,

    -- Скасовані
    COUNTIF(status = 'cancelled') AS cancelled_orders,

    -- Частка скасувань у відсотках
    ROUND(
        SAFE_DIVIDE(
            COUNTIF(status = 'cancelled') * 100,
            COUNT(*)
        ), 2
    ) AS cancellation_rate_pct,

    -- Середній чек доставлених замовлень
    ROUND(
        AVG(
            IF(status = 'delivered', total_uah, NULL)
        ), 2
    ) AS avg_order_value_uah,

    -- Сума знижок для доставлених замовлень
    ROUND(
        SUM(
            IF(
                status = 'delivered',
                COALESCE(discount_clean, 0),
                0
            )
        ), 2
    ) AS total_discount_uah,

    -- Контроль початкових від'ємних знижок
    COUNTIF(discount_uah < 0) AS negative_discount_count

FROM promo_data

GROUP BY promo_group
ORDER BY total_orders DESC;
