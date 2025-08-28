WITH monthly_sales AS (
	SELECT
		DATE_TRUNC('month', o.order_datetime) AS MONTH,
		SUM(oi.quantity * p.price * CASE WHEN oi.on_sale THEN 0.8 ELSE 1 END) AS revenue
	FROM
		orders o
	JOIN order_items oi ON
		o.order_id = oi.order_id
	JOIN products p ON
		oi.product_id = p.product_id
	WHERE
		o.status = 'Delivered'
	GROUP BY
		DATE_TRUNC('month', o.order_datetime)
)
SELECT
	MONTH,
	revenue,
	LAG(revenue) OVER (ORDER BY MONTH) AS prev_month_revenue,
	revenue - LAG(revenue) OVER (ORDER BY MONTH) AS revenue_change,
	ROUND((revenue - LAG(revenue) OVER (ORDER BY MONTH)) * 100.0 / (LAG(revenue) OVER (ORDER BY MONTH)), 2) AS revenue_change_percent
FROM
	monthly_sales
ORDER BY
	MONTH DESC;