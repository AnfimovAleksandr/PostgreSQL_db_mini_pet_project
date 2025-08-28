SELECT
	DATE_TRUNC('month', order_datetime) AS MONTH,
	payment_method,
	COUNT(*) AS order_count,
	SUM(total_amount) AS total_revenue,
	SUM(total_amount) / SUM(SUM(total_amount)) OVER (PARTITION BY DATE_TRUNC('month', order_datetime)) AS revenue_share,
	SUM(total_amount) - LAG(SUM(total_amount)) OVER (PARTITION BY payment_method
ORDER BY
	DATE_TRUNC('month', order_datetime)) AS revenue_change
FROM
	(
	SELECT
		o.order_id,
		o.order_datetime,
		o.payment_method,
		SUM(oi.quantity * p.price * CASE WHEN oi.on_sale THEN 0.8 ELSE 1 END) AS total_amount
	FROM
		orders o
	JOIN order_items oi ON
		o.order_id = oi.order_id
	JOIN products p ON
		oi.product_id = p.product_id
	GROUP BY
		o.order_id,
		o.order_datetime,
		o.payment_method
) AS order_totals
GROUP BY
	DATE_TRUNC('month', order_datetime),
	payment_method
ORDER BY
	MONTH DESC,
	revenue_share DESC;