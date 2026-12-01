-- Завдання 2.17. Віконна функція LAG
-- Динаміка GMV: MoM та YoY
-- Очищення відповідає завданню 2.4.
-- Вихідні таблиці не змінюємо.

WITH dedup AS (

    -- Нумеруємо дублікати замовлень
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

    -- GMV і кількість доставок за місяцями
    SELECT
        DATE_TRUNC(order_date, MONTH) AS month,
        COUNT(*) AS delivered_orders,
        ROUND(SUM(total_uah), 2) AS gmv_uah

    FROM orders_clean

    WHERE status = 'delivered'
        AND order_date BETWEEN
            DATE '2024-01-01' AND DATE '2025-12-31'

    GROUP BY month
),

calendar_months AS (

    -- Створюємо повний календар із 24 місяців,
    -- щоб LAG(..., 12) означав саме рік тому.

    SELECT month
    FROM UNNEST(
        GENERATE_DATE_ARRAY(
            DATE '2024-01-01',
            DATE '2025-12-01',
            INTERVAL 1 MONTH
        )
    ) AS month
),

monthly_complete AS (

    -- Додаємо місяці без замовлень, якщо такі є
    SELECT
        c.month,
        COALESCE(m.delivered_orders, 0) AS delivered_orders,
        COALESCE(m.gmv_uah, 0) AS gmv_uah

    FROM calendar_months c

    LEFT JOIN monthly_gmv m
        USING (month)
),

gmv_with_lag AS (

    -- Отримуємо GMV попереднього місяця
    -- та того самого місяця минулого року

    SELECT
        *,
        LAG(gmv_uah, 1) OVER (
            ORDER BY month
        ) AS previous_month_gmv,

        LAG(gmv_uah, 12) OVER (
            ORDER BY month
        ) AS previous_year_gmv

    FROM monthly_complete
)

SELECT
    month,
    delivered_orders,
    gmv_uah,

    -- GMV попереднього місяця
    previous_month_gmv,

    -- Зміна до попереднього місяця, %
    ROUND(
        100 * SAFE_DIVIDE(
            gmv_uah - previous_month_gmv,
            previous_month_gmv
        ), 2
    ) AS mom_change_pct,

    -- GMV того самого місяця попереднього року
    previous_year_gmv,

    -- Річна зміна, %
    ROUND(
        100 * SAFE_DIVIDE(
            gmv_uah - previous_year_gmv,
            previous_year_gmv
        ), 2
    ) AS yoy_change_pct

FROM gmv_with_lag

ORDER BY month;
