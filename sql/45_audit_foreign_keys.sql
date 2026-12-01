WITH fk_checks AS (

  SELECT
    'orders -> customers' AS relationship,
    o.customer_id AS fk,
    c.customer_id AS matched_key
  FROM `yizhaporuch-final-project.yizha_poruch.orders` o
  LEFT JOIN (
    SELECT DISTINCT customer_id
    FROM `yizhaporuch-final-project.yizha_poruch.customers`
  ) c USING (customer_id)

  UNION ALL

  SELECT
    'orders -> restaurants',
    o.restaurant_id,
    r.restaurant_id
  FROM `yizhaporuch-final-project.yizha_poruch.orders` o
  LEFT JOIN `yizhaporuch-final-project.yizha_poruch.restaurants` r
    USING (restaurant_id)

  UNION ALL

  SELECT
    'orders -> couriers',
    o.courier_id,
    c.courier_id
  FROM `yizhaporuch-final-project.yizha_poruch.orders` o
  LEFT JOIN `yizhaporuch-final-project.yizha_poruch.couriers` c
    USING (courier_id)

  UNION ALL

  SELECT
    'restaurants -> cities',
    r.city,
    c.city
  FROM `yizhaporuch-final-project.yizha_poruch.restaurants` r
  LEFT JOIN `yizhaporuch-final-project.yizha_poruch.cities` c
    USING (city)

  UNION ALL

  SELECT
    'couriers -> cities',
    r.city,
    c.city
  FROM `yizhaporuch-final-project.yizha_poruch.couriers` r
  LEFT JOIN `yizhaporuch-final-project.yizha_poruch.cities` c
    USING (city)

  UNION ALL

  SELECT
    'customers -> cities',
    r.city,
    c.city
  FROM `yizhaporuch-final-project.yizha_poruch.customers` r
  LEFT JOIN `yizhaporuch-final-project.yizha_poruch.cities` c
    USING (city)

  UNION ALL

  SELECT
    'vw_customers_clean -> cities',
    r.city,
    c.city
  FROM `yizhaporuch-final-project.yizha_poruch.vw_customers_clean` r
  LEFT JOIN `yizhaporuch-final-project.yizha_poruch.cities` c
    USING (city)

  UNION ALL

  SELECT
    'weather_daily -> cities',
    w.city,
    c.city
  FROM `yizhaporuch-final-project.yizha_poruch.weather_daily` w
  LEFT JOIN `yizhaporuch-final-project.yizha_poruch.cities` c
    USING (city)

  UNION ALL

  SELECT
    'marketing_spend -> cities',
    m.city,
    c.city
  FROM `yizhaporuch-final-project.yizha_poruch.marketing_spend` m
  LEFT JOIN `yizhaporuch-final-project.yizha_poruch.cities` c
    USING (city)

  UNION ALL

  SELECT
    'ab_test_sessions -> customers',
    a.customer_id,
    c.customer_id
  FROM `yizhaporuch-final-project.yizha_poruch.ab_test_sessions` a
  LEFT JOIN `yizhaporuch-final-project.yizha_poruch.vw_customers_clean` c
    USING (customer_id)

  UNION ALL

  SELECT
    'vw_orders_clean -> vw_customers_clean',
    o.customer_id,
    c.customer_id
  FROM `yizhaporuch-final-project.yizha_poruch.vw_orders_clean` o
  LEFT JOIN `yizhaporuch-final-project.yizha_poruch.vw_customers_clean` c
    USING (customer_id)

)

SELECT
  relationship,
  COUNT(*) AS total_rows,
  COUNTIF(fk IS NULL OR TRIM(fk) = '') AS missing_fk,
  COUNTIF(matched_key IS NOT NULL) AS matched_rows,
  COUNTIF(
    fk IS NOT NULL
    AND TRIM(fk) != ''
    AND matched_key IS NULL
  ) AS orphan_rows

FROM fk_checks
GROUP BY relationship
ORDER BY relationship;