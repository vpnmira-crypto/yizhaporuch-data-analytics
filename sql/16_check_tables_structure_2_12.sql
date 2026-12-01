-- Завдання 2.12
-- Перевірка структури таблиць для розрахунку CAC

SELECT
    table_name,  -- Назва таблиці

    STRING_AGG(
        CONCAT(column_name, ' (', data_type, ')'),
        ', '
        ORDER BY ordinal_position
    ) AS columns_info  -- Колонки та їхні типи

FROM `yizhaporuch-final-project.yizha_poruch.INFORMATION_SCHEMA.COLUMNS`

GROUP BY table_name
ORDER BY table_name;
