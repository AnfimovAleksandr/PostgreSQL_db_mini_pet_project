SELECT
	s.supplier_id,
	s.company_name,
	p.product_id,
	p.product_name,
	p.price,
	c.name AS category_name
FROM
	suppliers s
LEFT JOIN suppliers_specialization ss ON
	s.supplier_id = ss.supplier_id
JOIN products p ON
	s.supplier_id = p.supplier_id
JOIN categories c ON
	p.category_id = c.category_id
WHERE
	ss.supplier_id IS NULL
	-- Поставщики без специализации
	AND p.price > ALL (
	SELECT
		AVG(price)
	FROM
		products p2
	WHERE
		p2.category_id = p.category_id
	GROUP BY
		p2.category_id
    )
	-- Товары дороже средней цены по категории
ORDER BY
	p.price DESC;