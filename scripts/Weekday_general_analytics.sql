SELECT 
    EXTRACT(DOW FROM o.order_datetime) AS day_of_week,
    TO_CHAR(o.order_datetime, 'Day') AS day_name,
    COUNT(o.order_id) AS order_count,
    AVG(order_total) AS avg_order_value,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY order_total) AS median_order_value,
    SUM(CASE WHEN oi.on_sale THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS discount_rate
FROM 
	orders o
JOIN (
    SELECT 
        order_id, 
        SUM(quantity * price * CASE WHEN on_sale THEN 0.8 ELSE 1 END) AS order_total
    FROM 
    	order_items oi
    JOIN products p ON 
    	oi.product_id = p.product_id
    GROUP BY 
    	order_id
) AS order_totals ON o.order_id = order_totals.order_id
JOIN 
	order_items oi ON 
		o.order_id = oi.order_id
GROUP BY 
	EXTRACT(DOW FROM o.order_datetime), 
	TO_CHAR(o.order_datetime, 'Day')
ORDER BY 
	day_of_week;