



-- Total orders kitne hain?
SELECT COUNT(*) AS Total_order 
FROM orders;

-- Total revenue kitna generate hua?

SELECT	SUM(price) AS Total_revenue 
FROM order_items;

-- Har order status ke andar kitne orders hain?
SELECT COUNT(*) AS Total_orders,order_status
FROM orders
GROUP BY order_status;

-- Har month kitne orders place hue?
SELECT 
	COUNT(order_id) AS Total_order,
	YEAR(order_purchase_timestamp) AS Order_year,
	MONTH(order_purchase_timestamp) AS Order_month
FROM orders
GROUP BY YEAR(order_purchase_timestamp),MONTH(order_purchase_timestamp)
ORDER BY Order_month DESC,Order_year ASC;