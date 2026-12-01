-- Завдання 2.12
-- Перевірка повноти даних для CAC

WITH customers_clean AS (

    -- Залишаємо одного клієнта на customer_id
    SELECT
        customer_id,
        DATE_TRUNC(signup_date, MONTH) AS month,
        LOWER(TRIM(city)) AS city,
        LOWER(TRIM(acquisition_channel)) AS channel

    FROM `yizhaporuch-final-project.yizha_poruch.customers`

    WHERE customer_id IS NOT NULL

    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY customer_id
        ORDER BY signup_date, city, acquisition_channel
    ) = 1
),

customers_monthly AS (

    -- Кількість клієнтів за місяцем, містом і каналом
    SELECT
        month,
        city,
        channel,
        COUNT(*) AS customers_count

    FROM customers_clean

    GROUP BY 1, 2, 3
),

marketing_monthly AS (

    -- Витрати за місяцем, містом і каналом
    SELECT
        DATE_TRUNC(month, MONTH) AS month,
        LOWER(TRIM(city)) AS city,
        LOWER(TRIM(channel)) AS channel,
        SUM(spend_uah) AS spend_uah

    FROM `yizhaporuch-final-project.yizha_poruch.marketing_spend`

    GROUP BY 1, 2, 3
),

comparison AS (

    -- Зберігаємо всі записи з обох таблиць
    SELECT
        COALESCE(c.month, m.month) AS month,
        COALESCE(c.channel, m.channel) AS channel,
        c.customers_count,
        m.spend_uah

    FROM customers_monthly c

    FULL OUTER JOIN marketing_monthly m
        USING (month, city, channel)
)

SELECT
    EXTRACT(YEAR FROM month) AS year,
    channel,

    -- Усі нові клієнти
    SUM(COALESCE(customers_count, 0))
        AS total_customers,

    -- Клієнти без відповідного запису витрат
    SUM(
        IF(spend_uah IS NULL,
           COALESCE(customers_count, 0), 0)
    ) AS customers_without_spend,

    -- Витрати без відповідної групи клієнтів
    ROUND(
        SUM(
            IF(customers_count IS NULL,
               COALESCE(spend_uah, 0), 0)
        ), 2
    ) AS spend_without_customers_uah

FROM comparison

WHERE EXTRACT(YEAR FROM month) IN (2024, 2025)

GROUP BY 1, 2
ORDER BY year, channel;
