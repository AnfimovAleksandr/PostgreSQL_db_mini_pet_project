WITH category_sales AS (
	SELECT
		DATE_TRUNC('month', o.order_datetime) AS MONTH,
		c.category_id,
		c.name AS category_name,
		SUM(oi.quantity) AS items_sold
	FROM
		orders o
	JOIN order_items oi ON
		o.order_id = oi.order_id
	JOIN products p ON
		oi.product_id = p.product_id
	JOIN categories c ON
		p.category_id = c.category_id
	GROUP BY
		DATE_TRUNC('month', o.order_datetime),
		c.category_id,
		c.name
)
SELECT
	MONTH,
	category_name,
	items_sold,
	SUM(items_sold) OVER (PARTITION BY category_name ORDER BY MONTH) AS cumulative_sales,
	RANK() OVER (PARTITION BY MONTH ORDER BY items_sold DESC) AS monthly_rank,
	items_sold - LAG(items_sold) OVER (PARTITION BY category_name ORDER BY MONTH) AS month_over_month_change
FROM
	category_sales
WHERE
	MONTH >= CURRENT_DATE - INTERVAL '1 year'
ORDER BY
	MONTH DESC,
	monthly_rank ASC;