-- Завдання 2.19. Віконна функція LEAD
-- Інтервали між замовленнями клієнтів
-- Очищення замовлень відповідає завданню 2.4.
-- Сирі таблиці не змінюємо.

WITH dedup AS (

    -- Нумеруємо дублікати order_id
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY order_id
            ORDER BY order_datetime
        ) AS rn

    FROM `yizhaporuch-final-project.yizha_poruch.orders`
),

orders_clean AS (

    -- Залишаємо очищені замовлення
    SELECT
        d.order_id,
        d.customer_id,
        d.order_datetime,
        d.status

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

customers_clean AS (

    -- Залишаємо по одному запису на клієнта
    SELECT
        customer_id,
        acquisition_channel,
        loyalty_member

    FROM `yizhaporuch-final-project.yizha_poruch.customers`

    WHERE customer_id IS NOT NULL

    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY customer_id
        ORDER BY signup_date
    ) = 1
),

next_orders AS (

    -- Знаходимо наступне замовлення
    -- окремо для кожного клієнта

    SELECT
        order_id,
        customer_id,
        order_datetime,

        LEAD(order_datetime) OVER (
            PARTITION BY customer_id
            ORDER BY order_datetime, order_id
        ) AS next_order_datetime

    FROM orders_clean

    WHERE customer_id IS NOT NULL
),

order_intervals AS (

    -- Обчислюємо кількість календарних днів
    -- між поточним і наступним замовленням

    SELECT
        n.customer_id,
        n.order_id,
        n.order_datetime,
        n.next_order_datetime,

        COALESCE(
            LOWER(TRIM(c.acquisition_channel)),
            'unknown'
        ) AS channel,

        CASE
            WHEN c.loyalty_member = 1 THEN '1'
            WHEN c.loyalty_member = 0 THEN '0'
            ELSE 'unknown'
        END AS loyalty_member,

        DATE_DIFF(
            DATE(n.next_order_datetime),
            DATE(n.order_datetime),
            DAY
        ) AS days_to_next_order

    FROM next_orders n

    LEFT JOIN customers_clean c
        ON n.customer_id = c.customer_id
)

SELECT
    channel,
    loyalty_member,

    -- Кількість клієнтів у сегменті
    COUNT(DISTINCT customer_id) AS customers_count,

    -- Кількість замовлень
    COUNT(*) AS orders_count,

    -- Кількість інтервалів між замовленнями
    COUNT(days_to_next_order) AS intervals_count,

    -- Середній інтервал у днях
    ROUND(
        AVG(days_to_next_order), 2
    ) AS avg_days_between_orders,

    -- Перевірка помилкових від'ємних інтервалів
    COUNTIF(days_to_next_order < 0)
        AS negative_intervals

FROM order_intervals

GROUP BY channel, loyalty_member

ORDER BY channel, loyalty_member;
