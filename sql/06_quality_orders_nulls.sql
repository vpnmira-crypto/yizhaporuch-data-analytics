-- Завдання 2.3.1
-- Перевірка NULL у таблиці orders

SELECT
    COUNT(*) AS total_rows,

    COUNTIF(order_id IS NULL) AS order_id_nulls,
    COUNTIF(customer_id IS NULL) AS customer_id_nulls,
    COUNTIF(restaurant_id IS NULL) AS restaurant_id_nulls,
    COUNTIF(courier_id IS NULL) AS courier_id_nulls,
    COUNTIF(order_datetime IS NULL) AS order_datetime_nulls,
    COUNTIF(platform IS NULL) AS platform_nulls,
    COUNTIF(payment_method IS NULL) AS payment_method_nulls,
    COUNTIF(items_count IS NULL) AS items_count_nulls,
    COUNTIF(subtotal_uah IS NULL) AS subtotal_uah_nulls,
    COUNTIF(discount_uah IS NULL) AS discount_uah_nulls,
    COUNTIF(delivery_fee_uah IS NULL) AS delivery_fee_uah_nulls,
    COUNTIF(total_uah IS NULL) AS total_uah_nulls,
    COUNTIF(tip_uah IS NULL) AS tip_uah_nulls,
    COUNTIF(promo_code IS NULL) AS promo_code_nulls,
    COUNTIF(distance_km IS NULL) AS distance_km_nulls,
    COUNTIF(status IS NULL) AS status_nulls,
    COUNTIF(cancel_reason IS NULL) AS cancel_reason_nulls,
    COUNTIF(prep_time_min IS NULL) AS prep_time_min_nulls,
    COUNTIF(promised_time_min IS NULL) AS promised_time_min_nulls,
    COUNTIF(delivery_time_min IS NULL) AS delivery_time_min_nulls,
    COUNTIF(customer_rating IS NULL) AS customer_rating_nulls

FROM
    `yizhaporuch-final-project.yizha_poruch.orders`;
