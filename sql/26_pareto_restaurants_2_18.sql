-- Завдання 2.18. Частина 2
-- Правило Парето: ресторани та 80% GMV
-- Аналіз за 2024–2025 роки
-- Сирі таблиці не змінюємо.

WITH dedup AS (

    -- Видаляємо дублікати замовлень
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY order_id
            ORDER BY order_datetime
        ) AS rn

    FROM `yizhaporuch-final-project.yizha_poruch.orders`
),

orders_clean AS (

    -- Застосовуємо очищення з 2.4
    SELECT
        d.order_id,
        d.restaurant_id,
        d.total_uah,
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
        AND DATE(d.order_datetime)
            BETWEEN '2024-01-01' AND '2025-12-31'
),

restaurant_gmv AS (

    -- Рахуємо GMV кожного ресторану.
    -- LEFT JOIN зберігає навіть ресторани
    -- без доставлених замовлень.

    SELECT
        r.restaurant_id,
        r.restaurant_name,
        r.city,

        COUNTIF(o.status = 'delivered')
            AS delivered_orders,

        SUM(
            IF(o.status = 'delivered',
               o.total_uah, 0)
        ) AS gmv_uah

    FROM `yizhaporuch-final-project.yizha_poruch.restaurants` r

    LEFT JOIN orders_clean o
        ON r.restaurant_id = o.restaurant_id

    GROUP BY 1, 2, 3
),

ranked AS (

    -- Ранжуємо ресторани за спаданням GMV.
    -- За однакового GMV порядок визначає ID.

    SELECT
        *,

        ROW_NUMBER() OVER (
            ORDER BY gmv_uah DESC, restaurant_id
        ) AS restaurant_rank,

        -- Загальний GMV усіх ресторанів
        SUM(gmv_uah) OVER ()
            AS total_gmv_uah,

        -- Накопичений GMV за рейтингом
        SUM(gmv_uah) OVER (
            ORDER BY gmv_uah DESC, restaurant_id
            ROWS BETWEEN UNBOUNDED PRECEDING
                     AND CURRENT ROW
        ) AS cumulative_gmv_uah

    FROM restaurant_gmv
),

pareto AS (

    -- Визначаємо мінімальну кількість
    -- ресторанів для досягнення 80% GMV.

    SELECT
        *,

        MIN(
            IF(
                cumulative_gmv_uah >= total_gmv_uah * 0.8,
                restaurant_rank,
                NULL
            )
        ) OVER () AS restaurants_for_80pct

    FROM ranked
)

SELECT
    restaurant_rank,
    restaurant_name,
    city,
    delivered_orders,

    ROUND(gmv_uah, 2) AS gmv_uah,

    ROUND(cumulative_gmv_uah, 2)
        AS cumulative_gmv_uah,

    -- Накопичена частка загального GMV
    ROUND(
        100 * SAFE_DIVIDE(
            cumulative_gmv_uah,
            total_gmv_uah
        ), 2
    ) AS cumulative_share_pct,

    -- Скільки ресторанів потрібно для 80%
    restaurants_for_80pct,

    -- Позначаємо ресторани, що формують
    -- перші щонайменше 80% обороту
    IF(
        restaurant_rank <= restaurants_for_80pct,
        'yes', 'no'
    ) AS pareto_80_group

FROM pareto

ORDER BY restaurant_rank;
