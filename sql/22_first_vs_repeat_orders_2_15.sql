-- Завдання 2.15. ROW_NUMBER
-- Перші та повторні замовлення клієнтів
-- Використовуємо очищення із завдання 2.4.

WITH dedup AS (

    -- Прибираємо дублікати замовлень
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY order_id
            ORDER BY order_datetime
        ) AS rn

    FROM `yizhaporuch-final-project.yizha_poruch.orders`
),

orders_clean AS (

    -- Залишаємо коректні замовлення
    SELECT
        d.order_id,
        d.customer_id,
        d.order_datetime,
        d.status,
        d.total_uah,
        d.promo_code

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

numbered_orders AS (

    -- Нумеруємо замовлення кожного клієнта.
    -- Нумерація починається з 1 для кожного customer_id.

    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY customer_id
            ORDER BY order_datetime, order_id
        ) AS order_number

    FROM orders_clean
    WHERE customer_id IS NOT NULL
),

order_groups AS (

    -- Розподіляємо замовлення на дві групи:
    -- перше замовлення і всі наступні

    SELECT
        *,
        CASE
            WHEN order_number = 1 THEN 'first_order'
            ELSE 'repeat_order'
        END AS order_type

    FROM numbered_orders
)

SELECT
    order_type,

    -- Кількість усіх замовлень
    COUNT(*) AS total_orders,

    -- Кількість доставлених
    COUNTIF(status = 'delivered') AS delivered_orders,

    -- Середній чек лише доставлених замовлень
    ROUND(
        AVG(
            IF(status = 'delivered', total_uah, NULL)
        ), 2
    ) AS avg_order_value_uah,

    -- Кількість замовлень із промокодами
    COUNTIF(
        TRIM(COALESCE(promo_code, '')) <> ''
    ) AS promo_orders,

    -- Частка промокодів серед усіх замовлень
    ROUND(
        100 * SAFE_DIVIDE(
            COUNTIF(
                TRIM(COALESCE(promo_code, '')) <> ''
            ),
            COUNT(*)
        ), 2
    ) AS promo_share_pct

FROM order_groups

GROUP BY order_type
ORDER BY order_type;
