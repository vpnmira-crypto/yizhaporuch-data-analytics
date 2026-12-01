-- Завдання 2.3
-- Перевірка NULL у customers
-- Перевірка дублікатів у orders і customers

WITH customer_check AS (
    SELECT
        COUNT(*) AS total_customers,
        COUNTIF(customer_id IS NULL) AS customer_id_nulls,
        COUNTIF(signup_date IS NULL) AS signup_date_nulls,
        COUNTIF(city IS NULL) AS city_nulls,
        COUNTIF(age IS NULL) AS age_nulls,
        COUNTIF(gender IS NULL) AS gender_nulls,
        COUNTIF(acquisition_channel IS NULL) AS acquisition_channel_nulls,
        COUNTIF(device_os IS NULL) AS device_os_nulls,
        COUNTIF(loyalty_member IS NULL) AS loyalty_member_nulls
    FROM `yizhaporuch-final-project.yizha_poruch.customers`
),

duplicate_orders AS (
    SELECT
        COUNT(*) AS duplicated_order_ids,
        COALESCE(SUM(n - 1), 0) AS extra_order_rows
    FROM (
        SELECT order_id, COUNT(*) AS n
        FROM `yizhaporuch-final-project.yizha_poruch.orders`
        GROUP BY order_id
        HAVING COUNT(*) > 1
    )
),

duplicate_customers AS (
    SELECT
        COUNT(*) AS duplicated_customer_ids,
        COALESCE(SUM(n - 1), 0) AS extra_customer_rows
    FROM (
        SELECT customer_id, COUNT(*) AS n
        FROM `yizhaporuch-final-project.yizha_poruch.customers`
        GROUP BY customer_id
        HAVING COUNT(*) > 1
    )
)

SELECT *
FROM customer_check
CROSS JOIN duplicate_orders
CROSS JOIN duplicate_customers;
