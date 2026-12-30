-- Payment methods ke according total payment amount calculate karo.
SELECT payment_type,SUM(payment_value) AS Total_payment
FROM order_payments
GROUP BY payment_type
ORDER BY Total_payment DESC;

-- Identify karo ki customers ne kitne orders mein multiple payment methods use kiye hain.

SELECT order_id, COUNT(DISTINCT(payment_type)) AS Total_payment_methods 
FROM order_payments
GROUP BY order_id
HAVING  COUNT(DISTINCT(payment_type)) > 1;

-- Har payment method ke according average payment amount calculate karo.
SELECT payment_type,AVG(payment_value) AS Average_payment
FROM order_payments
GROUP BY payment_type
ORDER BY Average_payment DESC;

-- Identify karo ki kaunse orders mein total payment amount ₹/currency units 500 se zyada hai.

SELECT order_id, SUM(payment_value) AS Total_payment
FROM order_payments
GROUP BY order_id
HAVING SUM(payment_value) > 500;


-- Total payment amount calculate karo
SELECT  sum(payment_value) AS Total_payment_amount 
FROM order_payments;

-- Total payment installments calculate karo.

SELECT SUM(payment_installments) AS Total_paymnet_installments 
FROM order_payments;

-- Sirf un orders ko show karo jahan installments 3 ya usse zyada hain.

SELECT order_id, SUM(payment_value) AS Total_paymnet,
	MAX(payment_installments) AS Total_payment_installment
FROM order_payments
GROUP BY order_id
HAVING MAX(payment_installments) >= 3;


/* Har order ka:
- order_id
- order_status
- Total_payment
Show karo  */

SELECT O.order_id, o.order_status, SUM(OP.payment_value) AS Total_payment
FROM orders AS O
JOIN order_payments AS OP
ON O.order_id = OP.order_id
GROUP BY O.order_id,O.order_status;

/* 
Har order status ke according calculate karo:
1. Total number of orders.
2. Total payment amount.
3. Average payment amount.
*/

SELECT 
	o.order_status,
	COUNT(DISTINCT(o.order_id)) AS Total_Orders,
	SUM(op.payment_value) AS Total_amount,
	AVG(op.payment_value) AS AVG_amount
FROM orders AS o
JOIN order_payments  AS op
ON o.order_id = op.order_id
GROUP BY o.order_status;

-- 2. 
WITH Order_Payment AS
(
    SELECT
        o.order_id,
        o.order_status,
        SUM(op.payment_value) AS Total_payment
    FROM orders AS o
    JOIN order_payments AS op
        ON o.order_id = op.order_id
    GROUP BY o.order_id, o.order_status
)

SELECT
    order_status,
    COUNT(order_id) AS Total_orders,
    SUM(Total_payment) AS Total_amount,
    AVG(Total_payment) AS Average_order_value
FROM Order_Payment
GROUP BY order_status;

-- Identify karo ki kitne orders aise hain jinka order_status = 'delivered' hai, lekin unka payment record available nahi hai.

SELECT COUNT(DISTINCT(o.order_id))
FROM orders AS o
LEFT JOIN order_payments AS op
ON o.order_id = op.order_id
WHERE o.order_status = 'delivered' AND op.payment_value IS NULL;


-- Har payment method ke according delivered orders ki total payment amount calculate karo.

SELECT 
    op.payment_type,
    SUM(op.payment_value) AS Total_amount
FROM orders AS o
JOIN order_payments AS op
ON o.order_id = op.order_id
WHERE o.order_status = 'delivered'
GROUP BY op.payment_type
ORDER BY Total_amount DESC;

-- Identify karo ki har customer ne total kitne orders place kiye hain aur un orders par kitna total payment hua hai.

SELECT 
    c.customer_id,
    count(DISTINCT(o.order_id)) AS Total_order,
    SUM(op.payment_value) AS Total_payment
FROM customers AS c
JOIN orders AS o
ON c.customer_id = o.customer_id
JOIN order_payments AS op
ON o.order_id = op.order_id
GROUP BY c.customer_id;

-- Customer Analysis
-- Top 10 customers identify karo jinhone sabse zyada total payment kiya hai.

SELECT 
    TOP 10 c.customer_id,
    count(DISTINCT(o.order_id)) AS Total_order,
    SUM(op.payment_value) AS Total_payment
FROM customers AS c
JOIN orders AS o
ON c.customer_id = o.customer_id
JOIN order_payments AS op
ON o.order_id = op.order_id
GROUP BY c.customer_id
ORDER BY Total_payment DESC;

-- Customers ko unke total spending ke basis par 3 categories mein divide karo:

SELECT 
o.customer_id,
SUM(payment_value) AS Total_payment,
CASE
    WHEN SUM(payment_value) > 1000 THEN 'high'
    WHEN SUM(payment_value) BETWEEN 500 AND 1000 THEN 'Medium'
    WHEN SUM(payment_value) <500 THEN 'Low'
    END Customer_category
FROM orders AS o
JOIN order_payments AS op
ON o.order_id = op.order_id
GROUP BY o.customer_id;


-- SOLVE WITH CTE-------------------------

WITH Total_payment AS 
(SELECT 
o.customer_id,
SUM(op.payment_value) AS Total_payment
FROM orders AS o
JOIN order_payments AS op
ON o.order_id = op.order_id
GROUP BY o.customer_id
)
SELECT
c.customer_id,
tp.Total_payment,
CASE
    WHEN Total_payment > 1000 THEN 'High'
    WHEN Total_payment BETWEEN 500 AND 1000 THEN 'Medium'
    WHEN Total_payment <500 THEN 'Low'
    END AS Customer_category    
FROM customers AS c
JOIN Total_payment AS tp
ON c.customer_id = tp.customer_id;

-- Har customer category mein kitne customers hain?

WITH Total_payment AS 
(SELECT 
o.customer_id,
SUM(op.payment_value) AS Total_payment
FROM orders AS o
JOIN order_payments AS op
ON o.order_id = op.order_id
GROUP BY o.customer_id
),
Customer_category AS
(
SELECT
CASE
    WHEN Total_payment > 1000 THEN 'High'
    WHEN Total_payment BETWEEN 500 AND 1000 THEN 'Medium'
    WHEN Total_payment <500 THEN 'Low'
    END AS Customer_category    
FROM customers AS c
JOIN Total_payment AS tp
ON c.customer_id = tp.customer_id
)
SELECT
Customer_category,
COUNT(*) AS Total_cutomers
FROM Customer_category AS c
GROUP BY Customer_category
ORDER BY Total_cutomers DESC;