SELECT
	c.name AS category_name,
	COUNT(oi.order_id) AS total_orders,
	COUNT(CASE WHEN oi.on_sale THEN 1 END) AS discounted_orders,
	ROUND(COUNT(CASE WHEN oi.on_sale THEN 1 END) * 100.0 / COUNT(oi.order_id), 2) AS discount_percentage,
	NTILE(4) OVER (
	ORDER BY COUNT(CASE WHEN oi.on_sale THEN 1 END) * 100.0 / COUNT(oi.order_id) DESC) AS quartile
FROM
	order_items oi
JOIN products p ON
	oi.product_id = p.product_id
JOIN categories c ON
	p.category_id = c.category_id
GROUP BY
	c.name
HAVING
	COUNT(oi.order_id) > 20
	-- Только популярные категории
ORDER BY
	discount_percentage DESC;