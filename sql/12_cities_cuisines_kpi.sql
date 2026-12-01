-- Завдання 2.7. Міста та кухні
-- GMV, дохід сервісу, AOV
-- Замовлення на 1000 жителів

WITH dedup AS (
  SELECT *,
    ROW_NUMBER() OVER (
      PARTITION BY order_id
      ORDER BY order_datetime
    ) AS rn
  FROM `yizhaporuch-final-project.yizha_poruch.orders`
),

orders_clean AS (
  SELECT
    d.* EXCEPT(rn),
    r.city,
    r.cuisine,
    r.commission_rate

  FROM dedup d
  JOIN `yizhaporuch-final-project.yizha_poruch.restaurants` r
    ON d.restaurant_id = r.restaurant_id

  WHERE d.rn = 1
    AND d.distance_km > 0
    AND d.distance_km <= 50
    AND (
      d.delivery_time_min IS NULL
      OR d.delivery_time_min BETWEEN 0 AND 300
    )
),

-- Розраховуємо показники за містами
city_kpi AS (
  SELECT
    'city' AS category,
    o.city AS name,

    COUNTIF(o.status = 'delivered') AS delivered_orders,

    ROUND(SUM(IF(
      o.status = 'delivered', o.total_uah, 0
    )), 2) AS gmv_uah,

    ROUND(SUM(IF(
      o.status = 'delivered',
      o.subtotal_uah * o.commission_rate
        + o.delivery_fee_uah
        - ABS(o.discount_uah),
      0
    )), 2) AS platform_revenue_uah,

    ROUND(SAFE_DIVIDE(
      SUM(IF(o.status = 'delivered', o.total_uah, 0)),
      COUNTIF(o.status = 'delivered')
    ), 2) AS aov_uah,

    ROUND(SAFE_DIVIDE(
      COUNTIF(o.status = 'delivered'),
      MAX(c.population_k)
    ), 2) AS orders_per_1000

  FROM orders_clean o
  LEFT JOIN `yizhaporuch-final-project.yizha_poruch.cities` c
    ON o.city = c.city

  GROUP BY o.city
),

-- Розраховуємо показники за типами кухні
cuisine_kpi AS (
  SELECT
    'cuisine' AS category,
    cuisine AS name,

    COUNTIF(status = 'delivered') AS delivered_orders,

    ROUND(SUM(IF(
      status = 'delivered', total_uah, 0
    )), 2) AS gmv_uah,

    ROUND(SUM(IF(
      status = 'delivered',
      subtotal_uah * commission_rate
        + delivery_fee_uah
        - ABS(discount_uah),
      0
    )), 2) AS platform_revenue_uah,

    ROUND(SAFE_DIVIDE(
      SUM(IF(status = 'delivered', total_uah, 0)),
      COUNTIF(status = 'delivered')
    ), 2) AS aov_uah,

    CAST(NULL AS FLOAT64) AS orders_per_1000

  FROM orders_clean
  GROUP BY cuisine

  -- Залишаємо кухні з понад 1000 доставок
  HAVING COUNTIF(status = 'delivered') > 1000
)

-- Об'єднуємо обидва рейтинги
SELECT * FROM city_kpi
UNION ALL
SELECT * FROM cuisine_kpi

ORDER BY category, gmv_uah DESC;
