-- =====================================================
-- Завдання 2.12. Доповнення
-- Цінність клієнтів за каналами та CAC
-- Запит №28 (виправлена версія)
-- BigQuery Standard SQL
-- Вихідні таблиці не змінюємо.
-- =====================================================

WITH customers_clean AS (

    -- 1. Прибираємо дублікати клієнтів.
    -- Кожен customer_id має залишитися один раз.

    SELECT
        customer_id,
        signup_date,

        COALESCE(
            NULLIF(
                LOWER(TRIM(acquisition_channel)), ''
            ),
            'unknown'
        ) AS channel

    FROM `yizhaporuch-final-project.yizha_poruch.customers`

    WHERE customer_id IS NOT NULL

    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY customer_id
        ORDER BY signup_date
    ) = 1
),

dedup AS (

    -- 2. Прибираємо дублікати замовлень.
    -- Залишаємо найраніший запис order_id.

    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY order_id
            ORDER BY order_datetime
        ) AS rn

    FROM `yizhaporuch-final-project.yizha_poruch.orders`
),

orders_clean AS (

    -- 3. Очищуємо замовлення за правилами 2.4.
    -- Розраховуємо дохід сервісу
    -- лише для доставлених замовлень.

    SELECT
        d.customer_id,
        d.order_id,
        d.status,
        d.total_uah,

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

        -- Допустима відстань доставки
        AND d.distance_km > 0
        AND d.distance_km <= 50

        -- Допустимий фактичний час доставки
        AND (
            d.delivery_time_min IS NULL
            OR d.delivery_time_min BETWEEN 0 AND 300
        )

        -- Період аналізу
        AND DATE(d.order_datetime)
            BETWEEN DATE '2024-01-01'
                AND DATE '2025-12-31'
),

channel_value AS (

    -- 4. Розраховуємо цінність клієнтів
    -- окремо для кожного каналу.

    -- ВАЖЛИВО:
    -- COUNT(DISTINCT c.customer_id)
    -- рахує унікальних клієнтів,
    -- а не рядки після JOIN.

    SELECT
        c.channel,

        -- Кількість унікальних клієнтів
        COUNT(DISTINCT c.customer_id)
            AS customers_count,

        -- Загальна кількість замовлень
        COUNT(o.order_id)
            AS orders_count,

        -- Замовлення на одного клієнта
        ROUND(
            SAFE_DIVIDE(
                COUNT(o.order_id),
                COUNT(DISTINCT c.customer_id)
            ), 2
        ) AS orders_per_customer,

        -- GMV на одного клієнта
        -- Лише доставлені замовлення
        ROUND(
            SAFE_DIVIDE(
                SUM(
                    IF(
                        o.status = 'delivered',
                        o.total_uah,
                        0
                    )
                ),
                COUNT(DISTINCT c.customer_id)
            ), 2
        ) AS gmv_per_customer_uah,

        -- Дохід сервісу на одного клієнта
        ROUND(
            SAFE_DIVIDE(
                COALESCE(SUM(o.platform_revenue), 0),
                COUNT(DISTINCT c.customer_id)
            ), 2
        ) AS revenue_per_customer_uah

    FROM customers_clean c

    LEFT JOIN orders_clean o
        ON c.customer_id = o.customer_id

    GROUP BY c.channel
),

new_customers AS (

    -- 5. Рахуємо нових клієнтів,
    -- зареєстрованих у 2024–2025 роках.

    SELECT
        channel,

        COUNT(*) AS new_customers_count

    FROM customers_clean

    WHERE signup_date
        BETWEEN DATE '2024-01-01'
            AND DATE '2025-12-31'

    GROUP BY channel
),

marketing AS (

    -- 6. Підсумовуємо маркетингові витрати
    -- за 2024–2025 роки для кожного каналу.

    SELECT
        LOWER(TRIM(channel)) AS channel,

        SUM(spend_uah) AS spend_uah

    FROM `yizhaporuch-final-project.yizha_poruch.marketing_spend`

    WHERE month
        BETWEEN DATE '2024-01-01'
            AND DATE '2025-12-31'

    GROUP BY channel
),

cac AS (

    -- 7. Розраховуємо CAC.
    -- CAC = маркетингові витрати /
    -- кількість нових клієнтів.

    SELECT
        n.channel,
        n.new_customers_count,
        m.spend_uah,

        ROUND(
            SAFE_DIVIDE(
                m.spend_uah,
                n.new_customers_count
            ), 2
        ) AS cac_uah

    FROM new_customers n

    LEFT JOIN marketing m
        ON n.channel = m.channel
)

-- =====================================================
-- 8. ПІДСУМКОВА ТАБЛИЦЯ
-- Порівнюємо дохід сервісу на клієнта з CAC.
-- Це не чистий прибуток і не повний LTV/CAC.
-- =====================================================

SELECT
    v.channel,

    v.customers_count,
    v.orders_count,
    v.orders_per_customer,

    v.gmv_per_customer_uah,
    v.revenue_per_customer_uah,

    c.new_customers_count,

    ROUND(c.spend_uah, 2)
        AS marketing_spend_uah,

    c.cac_uah,

    -- Різниця між доходом на клієнта та CAC
    ROUND(
        v.revenue_per_customer_uah - c.cac_uah,
        2
    ) AS revenue_minus_cac_uah

FROM channel_value v

LEFT JOIN cac c
    ON v.channel = c.channel

ORDER BY revenue_minus_cac_uah DESC NULLS LAST;
