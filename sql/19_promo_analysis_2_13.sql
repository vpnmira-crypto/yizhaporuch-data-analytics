-- Завдання 2.13. Аналіз промокодів
-- Запит №19
-- Вихідну таблицю не змінюємо.

WITH orders_unique AS (

    -- Прибираємо повторення order_id.
    -- Це попереднє очищення, яке ще потрібно
    -- звірити з правилами завдання 2.4.

    SELECT *
    FROM `yizhaporuch-final-project.yizha_poruch.orders`

    WHERE order_id IS NOT NULL

    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY order_id
        ORDER BY order_datetime DESC, status
    ) = 1
),

promo_data AS (

    -- Визначаємо промокод для кожного замовлення.
    -- Порожні значення об'єднуємо в одну групу.

    SELECT
        order_id,
        status,
        total_uah,
        discount_uah,

        CASE
            WHEN promo_code IS NULL
                 OR TRIM(promo_code) = ''
            THEN 'NO_PROMO'
            ELSE UPPER(TRIM(promo_code))
        END AS promo_group

    FROM orders_unique
)

SELECT
    promo_group,

    -- Загальна кількість замовлень
    COUNT(*) AS total_orders,

    -- Доставлені замовлення
    COUNTIF(status = 'delivered') AS delivered_orders,

    -- Скасовані замовлення
    COUNTIF(status = 'cancelled') AS cancelled_orders,

    -- Відсоток скасувань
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

    -- Загальна сума додатних знижок
    -- для доставлених замовлень
    ROUND(
        SUM(
            IF(
                status = 'delivered'
                AND discount_uah > 0,
                discount_uah,
                0
            )
        ), 2
    ) AS total_discount_uah,

    -- Контроль помилкових від'ємних знижок
    COUNTIF(discount_uah < 0) AS negative_discount_count

FROM promo_data

GROUP BY promo_group

ORDER BY total_orders DESC;
