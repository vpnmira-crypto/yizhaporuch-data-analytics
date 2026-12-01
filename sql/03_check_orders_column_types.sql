-- Завдання 2.1
-- Перевірка типів колонок таблиці orders

SELECT
    column_name,
    data_type
FROM
    `yizhaporuch-final-project.yizha_poruch.INFORMATION_SCHEMA.COLUMNS`
WHERE
    table_name = 'orders'
ORDER BY
    ordinal_position;
