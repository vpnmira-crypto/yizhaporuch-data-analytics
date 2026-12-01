-- Завдання 2.18. Частина 1
-- Накопичений GMV з початку року.
-- Використовуємо очищення з 2.4.
-- Вихідні таблиці не змінюємо.

WITH dedup AS (

    -- Прибираємо повторення order_id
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
        DATE(d.order_datetime) AS order_date,
        d.status,
        d.total_uah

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

monthly_gmv AS (

    -- Підраховуємо GMV за кожен місяць
    SELECT
        EXTRACT(YEAR FROM order_date) AS year,
        DATE_TRUNC(order_date, MONTH) AS month,

        COUNT(*) AS delivered_orders,
        SUM(total_uah) AS gmv_uah

    FROM orders_clean

    WHERE status = 'delivered'
        AND order_date BETWEEN
            DATE '2024-01-01'
            AND DATE '2025-12-31'

    GROUP BY year, month
)

SELECT
    year,
    month,
    delivered_orders,

    -- GMV поточного місяця
    ROUND(gmv_uah, 2) AS monthly_gmv_uah,

    -- Накопичуємо GMV від початку року
    ROUND(
        SUM(gmv_uah) OVER (
            PARTITION BY year
            ORDER BY month
            ROWS BETWEEN UNBOUNDED PRECEDING
                     AND CURRENT ROW
        ), 2
    ) AS cumulative_gmv_uah

FROM monthly_gmv

ORDER BY year, month;
