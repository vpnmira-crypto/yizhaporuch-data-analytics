-- Завдання 2.16. RANK
-- Топ-3 ресторани за GMV у кожному місті за 2025 рік.
-- Використовуємо правила очищення з 2.4.

WITH dedup AS (

    -- Прибираємо дублікати order_id
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY order_id
            ORDER BY order_datetime
        ) AS rn

    FROM `yizhaporuch-final-project.yizha_poruch.orders`
),

orders_clean AS (

    -- Очищені замовлення та інформація про ресторан
    SELECT
        d.order_id,
        d.order_datetime,
        d.status,
        d.total_uah,
        r.restaurant_id,
        r.restaurant_name,
        r.city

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

restaurant_gmv AS (

    -- Рахуємо GMV і кількість доставок
    -- окремо для кожного ресторану за 2025 рік

    SELECT
        city,
        restaurant_id,
        restaurant_name,

        COUNT(*) AS delivered_orders,

        ROUND(SUM(total_uah), 2) AS gmv_uah

    FROM orders_clean

    WHERE status = 'delivered'
        AND DATE(order_datetime)
            BETWEEN '2025-01-01' AND '2025-12-31'

    GROUP BY
        city,
        restaurant_id,
        restaurant_name
),

ranked AS (

    -- Визначаємо місце ресторану всередині міста
    SELECT
        *,

        RANK() OVER (
            PARTITION BY city
            ORDER BY gmv_uah DESC
        ) AS city_rank

    FROM restaurant_gmv
)

-- Виводимо перші три місця в кожному місті
SELECT
    city,
    city_rank,
    restaurant_name,
    delivered_orders,
    gmv_uah

FROM ranked

WHERE city_rank <= 3

ORDER BY city, city_rank, restaurant_name;
