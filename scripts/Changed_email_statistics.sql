SELECT 
    c1.customer_id AS new_version_id,
    c2.customer_id AS old_version_id,
    c2.email AS old_email,
    c1.email AS new_email,
    c1.registration_datetime AS change_date,
    MIN(o.order_datetime) AS first_order_after_change,
    MIN(o.order_datetime) - c1.registration_datetime AS time_to_first_order
FROM customers_scd c1
JOIN customers_history ch ON c1.customer_id = ch.current_customer_id
JOIN customers_scd c2 ON ch.previous_customer_id = c2.customer_id
JOIN orders o ON c1.customer_id = o.customer_id
WHERE 
    c1.email != c2.email  -- Изменили email
    AND o.order_datetime > c1.registration_datetime  -- Заказ после изменения
    AND EXISTS (
        SELECT 1 
        FROM orders o2 
        WHERE o2.customer_id = c2.customer_id 
          AND o2.order_datetime < c1.registration_datetime
    )  -- Были заказы до изменения
GROUP BY c1.customer_id, c2.customer_id, c2.email, c1.email, c1.registration_datetime
ORDER BY time_to_first_order
LIMIT 10;

