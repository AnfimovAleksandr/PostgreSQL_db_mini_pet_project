WITH category_revenue_ranks AS (
	SELECT
		c.name,
		SUM(oi.quantity * p.price * CASE WHEN oi.on_sale THEN 0.8 ELSE 1 END) AS total_revenue,
		RANK() OVER (
			ORDER BY SUM(oi.quantity * p.price * CASE WHEN oi.on_sale THEN 0.8 ELSE 1 END) DESC
		) AS category_rank
	FROM
		orders o
	JOIN order_items oi ON
		o.order_id = oi.order_id
	JOIN products p ON
		oi.product_id = p.product_id
	JOIN categories c ON
		c.category_id = p.category_id
	WHERE
		o.status = 'Delivered'
	GROUP BY
		c.name
)
SELECT *
FROM 
	category_revenue_ranks
WHERE 
	category_rank <= 10
ORDER BY
	revenue DESC

