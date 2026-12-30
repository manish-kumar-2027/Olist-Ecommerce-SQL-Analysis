-- Customers table mein NULL values kitni hain in each column?

SELECT COUNT(*) AS Total_null_value
FROM customers
WHERE customer_id IS NULL;

-- Kya customer_id mein duplicate records hain?

SELECT customer_id
FROM customers
GROUP BY customer_id
HAVING COUNT(*) > 1;

-- Kya customer_city mein blank values hain?
SELECT COUNT(*)
FROM customers
WHERE customer_city IS NULL;

-- customer_city mein empty strings kitni hain?
SELECT COUNT(*)
FROM customers
WHERE TRIM(customer_city) = '';

-- customer_city mein sirf spaces wali values kitni hain?
SELECT COUNT(*)
FROM customers
WHERE customer_city = ' ';

-- customer_unique_id mein NULL values check karo.
SELECT COUNT(*) AS Null_unique_customer_id
FROM customers
WHERE customer_unique_id IS NULL;

-- Check karo ki order_id mein NULL values hain ya nahi.
SELECT COUNT(*) AS Null_order_id
FROM orders
WHERE order_id IS NULL;

-- Duplicate order_id identify karo.
SELECT 
    order_id,
    COUNT(*) AS Duplicate_count
FROM orders
GROUP BY order_id
HAVING COUNT(*) > 1;

-- Check karo ki customer_id missing hai ya nahi.
SELECT COUNT(*) AS Missing_customer_id
FROM orders
WHERE customer_id IS NULL;

-- Check karo ki order_purchase_timestamp missing hai ya nahi.

SELECT COUNT(*) AS Missing_purchase_date
FROM orders
WHERE order_purchase_timestamp IS NULL;

-- Check karo ki price zero ya negative hai ya nahi.
SELECT *
FROM order_items
WHERE price <= 0;

-- Check karo ki freight_value negative hai ya nahi.

SELECT *
FROM order_items
WHERE freight_value < 0;

-- Duplicate order items identify karo.

SELECT 
    order_id,
    order_item_id,
    COUNT(*) AS Duplicate_count
FROM order_items
GROUP BY order_id, order_item_id
HAVING COUNT(*) > 1;

-- Check karo ki payment_value NULL hai ya nahi.

SELECT COUNT(*) AS Null_payment_value
FROM order_payments
WHERE payment_value IS NULL;

-- Negative payment values identify karo.

SELECT *
FROM order_payments
WHERE payment_value < 0;

-- Invalid payment_installments identify karo.

SELECT *
FROM order_payments
WHERE payment_installments <= 0;

-- Check karo ki product_category_name missing hai ya nahi.

SELECT COUNT(*) AS Missing_category
FROM products
WHERE product_category_name IS NULL
   OR TRIM(product_category_name) = '';

-- Negative product weight identify karo.

SELECT *
FROM products
WHERE product_weight_g < 0;

-- Invalid product dimensions identify karo.

SELECT *
FROM products
WHERE product_length_cm <= 0
   OR product_height_cm <= 0
   OR product_width_cm <= 0;

-- Check karo ki seller_id duplicate hai ya nahi.

SELECT 
    seller_id,
    COUNT(*) AS Duplicate_count
FROM sellers
GROUP BY seller_id
HAVING COUNT(*) > 1;

-- Seller city aur state mein missing values check karo.

SELECT *
FROM sellers
WHERE seller_city IS NULL
   OR TRIM(seller_city) = ''
   OR seller_state IS NULL
   OR TRIM(seller_state) = '';

 --  Check karo ki review_score valid range (1–5) mein hai ya nahi.

 SELECT *
FROM order_reviews
WHERE review_score NOT BETWEEN 1 AND 5
   OR review_score IS NULL;


-- Check karo ki review_id duplicate hai ya nahi.

SELECT 
    review_id,
    COUNT(*) AS Duplicate_count
FROM order_reviews
GROUP BY review_id
HAVING COUNT(*) > 1;