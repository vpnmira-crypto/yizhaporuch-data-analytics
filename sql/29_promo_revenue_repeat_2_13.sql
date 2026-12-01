-- Завдання 2.13. Доповнення
-- Дохід за промокодами та повторні замовлення
-- після WELCOME20.
-- Очищення відповідає завданню 2.4.
-- Сирі таблиці не змінюємо.

WITH dedup AS (

    -- 1. Прибираємо дублікати замовлень
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY order_id
            ORDER BY order_datetime
        ) AS rn

    FROM `yizhaporuch-final-project.yizha_poruch.orders`
),

orders_clean AS (

    -- 2. Очищуємо замовлення
    -- і розраховуємо дохід сервісу

    SELECT
        d.order_id,
        d.customer_id,
        d.order_datetime,
        d.status,
        d.subtotal_uah,

        ABS(d.discount_uah) AS discount_clean,

        CASE
            WHEN TRIM(COALESCE(d.promo_code, '')) = ''
                THEN 'NO_PROMO'
            ELSE UPPER(TRIM(d.promo_code))
        END AS promo_group,

        CASE
            WHEN d.status = 'delivered'
            THEN
                d.subtotal_uah * r.commission_rate
                + d.delivery_fee_uah
                - ABS(d.discount_uah)
        END AS platform_revenue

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

promo_stats AS (

    -- 3. Показники за кожним промокодом

    SELECT
        promo_group,

        COUNT(*) AS total_orders,

        COUNTIF(status = 'delivered')
            AS delivered_orders,

        -- Середня вартість їжі до знижки
        -- для доставлених замовлень
        ROUND(
            AVG(
                IF(status = 'delivered',
                   subtotal_uah, NULL)
            ), 2
        ) AS avg_subtotal_uah,

        -- Знижки для доставлених замовлень
        ROUND(
            SUM(
                IF(status = 'delivered',
                   COALESCE(discount_clean, 0), 0)
            ), 2
        ) AS total_discount_uah,

        -- Дохід платформи
        ROUND(
            SUM(COALESCE(platform_revenue, 0)),
            2
        ) AS platform_revenue_uah

    FROM orders_clean

    GROUP BY promo_group
),

numbered_orders AS (

    -- 4. Нумеруємо замовлення кожного клієнта
    -- та рахуємо їх загальну кількість

    SELECT
        *,

        ROW_NUMBER() OVER (
            PARTITION BY customer_id
            ORDER BY order_datetime, order_id
        ) AS order_number,

        COUNT(*) OVER (
            PARTITION BY customer_id
        ) AS customer_orders_count

    FROM orders_clean

    WHERE customer_id IS NOT NULL
),

welcome_first AS (

    -- 5. Знаходимо перше доставлене замовлення
    -- кожного клієнта з промокодом WELCOME20

    SELECT
        customer_id,

        MIN(order_number)
            AS first_welcome_order_number,

        MAX(customer_orders_count)
            AS customer_orders_count

    FROM numbered_orders

    WHERE promo_group = 'WELCOME20'
        AND status = 'delivered'

    GROUP BY customer_id
),

welcome_repeat AS (

    -- 6. Перевіряємо, чи було після WELCOME20
    -- хоча б ще одне замовлення

    SELECT
        COUNT(*) AS welcome_customers,

        COUNTIF(
            customer_orders_count >
            first_welcome_order_number
        ) AS returning_customers,

        ROUND(
            100 * SAFE_DIVIDE(
                COUNTIF(
                    customer_orders_count >
                    first_welcome_order_number
                ),
                COUNT(*)
            ), 2
        ) AS repeat_rate_pct

    FROM welcome_first
)

-- 7. Підсумкова таблиця

SELECT
    p.*,

    -- Повторні замовлення показуємо
    -- лише для WELCOME20

    IF(p.promo_group = 'WELCOME20',
       w.welcome_customers, NULL)
       AS welcome_customers,

    IF(p.promo_group = 'WELCOME20',
       w.returning_customers, NULL)
       AS returning_customers,

    IF(p.promo_group = 'WELCOME20',
       w.repeat_rate_pct, NULL)
       AS repeat_rate_pct

FROM promo_stats p

CROSS JOIN welcome_repeat w

ORDER BY p.total_orders DESC;
