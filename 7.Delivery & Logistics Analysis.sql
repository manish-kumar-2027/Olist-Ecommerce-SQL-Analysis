-- Olist mein total kitne orders successfully deliver hue hain?

SELECT COUNT(*) AS Total_deleivered_orders
FROM orders
WHERE order_status = 'delivered';

-- Average mein Olist ko customer tak order deliver karne mein kitne din lagte hain?

SELECT 
	AVG(DATEDIFF(DAY, order_purchase_timestamp, 
	order_delivered_customer_date)) AS AVERAGE_DELIVERY_TIME
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL;

-- Find the total number of orders where the actual delivery date is later than the estimated delivery date.

SELECT COUNT(*) AS Delayed_order
FROM orders
WHERE order_status = 'delivered' AND 
	order_delivered_customer_date > order_estimated_delivery_date;

-- Calculate the percentage of delivered orders that reached customers on or before the estimated delivery date.

SELECT
    SUM(CASE 
            WHEN order_delivered_customer_date <= order_estimated_delivery_date 
            THEN 1 
            ELSE 0 
        END) * 100.0 / COUNT(*) AS On_Time_Delivery_Percentage
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_estimated_delivery_date IS NOT NULL;


/*
Calculate:
1. Average actual delivery time (in days).
2. Average estimated delivery time (in days).
*/

SELECT 
	AVG(DATEDIFF(DAY, order_purchase_timestamp, 
	order_delivered_customer_date)) AS AVERAGE_DELIVERY_TIME,
	AVG(DATEDIFF(DAY, order_purchase_timestamp, 
	order_estimated_delivery_date)) AS AVERAGE_Estimated_DELIVERY_TIME
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND  order_estimated_delivery_date IS NOT NULL;

-- Find the average actual delivery time for each customer state.
SELECT c.customer_state,
	AVG(DATEDIFF(DAY, order_purchase_timestamp, 
	order_delivered_customer_date)) AS AVERAGE_DELIVERY_TIME
FROM orders AS o
JOIN customers AS c
ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY c.customer_state
ORDER BY AVERAGE_DELIVERY_TIME DESC;

-- Find the average freight charge across all order items.

SELECT AVG(freight_value) AS Average_freight
FROM order_items;

-- Find the top 10 customer states with the highest number of delayed orders.

SELECT TOP 10 c.customer_state,COUNT(o.order_id) AS Delayed_order
FROM orders AS o
JOIN customers AS c
ON o.customer_id = c.customer_id
WHERE order_status = 'delivered' AND 
	order_delivered_customer_date > order_estimated_delivery_date
GROUP BY c.customer_state
ORDER BY Delayed_order DESC;