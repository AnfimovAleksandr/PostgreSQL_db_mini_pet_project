WITH cat_stats AS (
	SELECT
		category_id,
		AVG(price) AS avg_price,
		STDDEV(price) AS stddev_price
	FROM
		products
	GROUP BY
		category_id
),
price_categories AS (
	SELECT
		p.product_id,
		p.product_name,
		c.name AS category_name,
		p.price,
		cat_stats.avg_price,
		p.price - cat_stats.avg_price AS price_diff,
		(p.price - cat_stats.avg_price) / NULLIF(cat_stats.avg_price, 0) AS price_diff_percent,
		CASE
			WHEN p.price > cat_stats.avg_price + 2 * cat_stats.stddev_price  THEN 'Overpriced'
			WHEN p.price < cat_stats.avg_price - 2 * cat_stats.stddev_price  THEN 'Underpriced'
			ELSE 'Normal'
		END AS price_status
	FROM
		products p
	JOIN categories c ON
		p.category_id = c.category_id
	JOIN cat_stats ON
		p.category_id = cat_stats.category_id
)
SELECT *
FROM price_categories
WHERE
	price_status != 'Normal'
ORDER BY
	ABS(price_diff_percent) DESC;