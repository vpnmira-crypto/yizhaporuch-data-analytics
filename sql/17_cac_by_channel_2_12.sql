-- Завдання 2.12. Канали залучення та CAC
-- Сирі таблиці не змінюємо.

WITH unique_customers AS (

    -- Прибираємо дублікати клієнтів.
    -- Для кожного customer_id залишаємо
    -- запис із найранішою датою реєстрації.

    SELECT
        customer_id,
        signup_date,
        LOWER(TRIM(city)) AS city,
        LOWER(TRIM(acquisition_channel)) AS channel

    FROM `yizhaporuch-final-project.yizha_poruch.customers`

    WHERE customer_id IS NOT NULL

    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY customer_id
        ORDER BY signup_date, city, acquisition_channel
    ) = 1
),

new_customers AS (

    -- Рахуємо нові реєстрації
    -- за місяцем, містом і каналом.

    SELECT
        DATE_TRUNC(signup_date, MONTH) AS month,
        city,
        channel,
        COUNT(*) AS customers_count

    FROM unique_customers

    WHERE signup_date IS NOT NULL

    GROUP BY 1, 2, 3
),

marketing AS (

    -- Підсумовуємо рекламні витрати.

    SELECT
        DATE_TRUNC(month, MONTH) AS month,
        LOWER(TRIM(city)) AS city,
        LOWER(TRIM(channel)) AS channel,
        SUM(spend_uah) AS spend_uah

    FROM `yizhaporuch-final-project.yizha_poruch.marketing_spend`

    GROUP BY 1, 2, 3
),

combined AS (

    -- Об'єднуємо клієнтів і витрати.
    -- FULL OUTER JOIN зберігає записи
    -- навіть без відповідної пари.

    SELECT
        month,
        city,
        channel,
        c.customers_count,
        m.spend_uah

    FROM new_customers c

    FULL OUTER JOIN marketing m
        USING (month, city, channel)
)

-- Підсумкові показники за роком і каналом.

SELECT
    EXTRACT(YEAR FROM month) AS year,
    channel,

    SUM(COALESCE(customers_count, 0))
        AS new_customers,

    ROUND(SUM(COALESCE(spend_uah, 0)), 2)
        AS marketing_spend_uah,

    -- CAC = витрати / кількість нових клієнтів.
    -- Якщо відсутні дані про витрати,
    -- повертаємо NULL, а не вигадуємо нуль.

    CASE
        WHEN COUNT(spend_uah) = 0 THEN NULL
        ELSE ROUND(
            SAFE_DIVIDE(
                SUM(COALESCE(spend_uah, 0)),
                SUM(COALESCE(customers_count, 0))
            ), 2
        )
    END AS cac_uah,

    -- Додаткові перевірки повноти даних.

    COUNTIF(
        customers_count IS NOT NULL
        AND spend_uah IS NULL
    ) AS groups_without_spend,

    COUNTIF(
        spend_uah IS NOT NULL
        AND customers_count IS NULL
    ) AS groups_without_customers

FROM combined

GROUP BY year, channel

ORDER BY year, cac_uah DESC;
