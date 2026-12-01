-- Завдання 2.2. Підготовка до ER-діаграми
-- Переглядаємо структуру всіх таблиць

SELECT
    table_name,        -- Назва таблиці
    column_name,       -- Назва колонки
    data_type          -- Тип даних колонки

FROM
    `yizhaporuch-final-project.yizha_poruch.INFORMATION_SCHEMA.COLUMNS`

ORDER BY
    table_name,        -- Сортуємо за назвою таблиці
    ordinal_position;  -- Зберігаємо порядок колонок
