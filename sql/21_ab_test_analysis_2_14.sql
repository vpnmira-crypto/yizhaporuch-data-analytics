-- Завдання 2.14. A/B-тест нового checkout
-- Запит №21
-- Порівнюємо control і treatment.
-- Вихідні дані не змінюємо.

WITH sessions AS (

    -- Підготовка даних A/B-тесту
    SELECT
        session_id,
        LOWER(TRIM(test_group)) AS test_group,
        LOWER(TRIM(device_os)) AS device_os,
        converted,
        order_value_uah,
        checkout_time_sec

    FROM `yizhaporuch-final-project.yizha_poruch.ab_test_sessions`
),

medians AS (

    -- Обчислюємо точну медіану часу checkout
    -- для кожної групи загалом і за пристроями

    SELECT
        *,

        PERCENTILE_CONT(
            checkout_time_sec, 0.5
        ) OVER (
            PARTITION BY test_group
        ) AS median_all,

        PERCENTILE_CONT(
            checkout_time_sec, 0.5
        ) OVER (
            PARTITION BY test_group, device_os
        ) AS median_device

    FROM sessions
),

results AS (

    -- Загальні результати двох груп
    SELECT
        'ALL' AS device_os,
        test_group,

        COUNT(*) AS sessions_count,

        COUNT(DISTINCT session_id) AS unique_sessions,

        COUNTIF(converted = 1) AS conversions,

        ROUND(
            100 * SAFE_DIVIDE(
                COUNTIF(converted = 1),
                COUNT(*)
            ), 2
        ) AS conversion_pct,

        -- Середній чек лише успішних замовлень
        ROUND(
            AVG(
                IF(converted = 1, order_value_uah, NULL)
            ), 2
        ) AS avg_order_value_uah,

        ROUND(MAX(median_all), 2)
            AS median_checkout_sec

    FROM medians
    GROUP BY test_group

    UNION ALL

    -- Ті самі показники окремо за пристроями
    SELECT
        device_os,
        test_group,

        COUNT(*) AS sessions_count,

        COUNT(DISTINCT session_id) AS unique_sessions,

        COUNTIF(converted = 1) AS conversions,

        ROUND(
            100 * SAFE_DIVIDE(
                COUNTIF(converted = 1),
                COUNT(*)
            ), 2
        ) AS conversion_pct,

        ROUND(
            AVG(
                IF(converted = 1, order_value_uah, NULL)
            ), 2
        ) AS avg_order_value_uah,

        ROUND(MAX(median_device), 2)
            AS median_checkout_sec

    FROM medians
    GROUP BY device_os, test_group
)

SELECT *
FROM results

ORDER BY
    CASE WHEN device_os = 'ALL' THEN 0 ELSE 1 END,
    device_os,
    test_group;
