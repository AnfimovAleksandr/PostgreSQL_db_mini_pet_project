WITH product_quantities_ranks AS (
	SELECT
		p.product_name,
		c.name AS category_name,
		SUM(oi.quantity) AS total_quantity,
		RANK() OVER (
			ORDER BY SUM(oi.quantity) DESC
		) AS product_rank
	FROM
		order_items oi
	JOIN products p ON
		oi.product_id = p.product_id
	JOIN categories c ON
		p.category_id = c.category_id
	GROUP BY
		p.product_name,
		c.name
)
SELECT *
FROM product_quantities_ranks
WHERE 
	product_rank <= 10
ORDER BY
	product_rank,
	total_quantity DESC
LIMIT 10;