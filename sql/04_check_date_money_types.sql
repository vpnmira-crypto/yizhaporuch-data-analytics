-- Завдання 2.1
-- Перевірка типів дат і грошових сум у таблицях

SELECT
    table_name,
    column_name,
    data_type

FROM
    `yizhaporuch-final-project.yizha_poruch.INFORMATION_SCHEMA.COLUMNS`

WHERE
    table_name != 'orders'
    AND (
        column_name LIKE '%date%'
        OR column_name LIKE '%uah'
        OR column_name IN ('month', 'partner_since')
    )

ORDER BY
    table_name,
    ordinal_position;
