WITH customer_orders AS (
SELECT
	o.customer_id,
	o.order_id,
	o.order_datetime,
	LAG(o.order_datetime) OVER (PARTITION BY o.customer_id
ORDER BY
	o.order_datetime) AS prev_order_datetime
FROM
	orders o
JOIN customers_scd c ON
	o.customer_id = c.customer_id
WHERE
	c.is_current = TRUE
	-- Только актуальные аккаунты клиентов
)
SELECT
	customer_id,
	AVG(order_datetime - prev_order_datetime) AS avg_time_between_orders,
	PERCENTILE_CONT(0.5) WITHIN GROUP (
	ORDER BY order_datetime - prev_order_datetime) AS median_time_between_orders
FROM
	customer_orders
WHERE
	prev_order_datetime IS NOT NULL
	-- Только повторные заказы
GROUP BY
	customer_id
HAVING
	COUNT(order_id) > 1
	-- Только клиенты с несколькими заказами
ORDER BY
	avg_time_between_orders
LIMIT 10 OFFSET 5;