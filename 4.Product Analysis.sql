
-- Top 10 highest-selling products identify karo.
SELECT TOP 10 COUNT(*) AS Total_sale_quantity,p.product_id,p.product_category_name
FROM order_items AS o
JOIN products AS p
ON o.product_id = p.product_id
GROUP BY p.product_id,p.product_category_name
ORDER BY Total_sale_quantity DESC;