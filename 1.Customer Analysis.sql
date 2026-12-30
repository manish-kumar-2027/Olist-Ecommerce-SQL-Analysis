CREATE DATABASE ecommerce_project;
USE ecommerce_project;
GO

-- Total customers kitne hain?
SELECT COUNT(*) AS Total_customers FROM customers;

-- 	Kitne unique cities hain?
SELECT 
	COUNT(DISTINCT(customer_city)) AS Total_unique_city
FROM customers;

-- 	Customers kis-kis state se hain?

SELECT DISTINCT(customer_state)
FROM customers;

-- Sirf SP state ke customers dikhao.

SELECT *
FROM customers
WHERE customer_state = 'SP';

-- Top 10 cities dikhao jahan sabse zyada customers hain.

SELECT TOP 10 COUNT(customer_id) AS Total_customer, customer_city 
FROM customers
GROUP BY customer_city
ORDER BY Total_customer DESC;

-- Har state mein kitne customers hain?
SELECT COUNT(customer_id) AS Total_customers,customer_state
FROM customers
GROUP BY customer_state;

-- customer_state mein kitne unique states hain?

SELECT COUNT(DISTINCT(customer_state)) AS Total_state
FROM customers;

-- Har city mein kitne customers hain? Sirf top 10 cities show karo.
SELECT TOP 10 COUNT(*) AS Total_customer, customer_city
FROM customers
GROUP BY customer_city
ORDER BY Total_customer DESC;

-- Kaunsi state mein sabse zyada customers hain?
SELECT TOP 1 COUNT(*) AS Total_customer , customer_state
FROM customers
GROUP BY customer_state
ORDER BY Total_customer DESC;

-- Kaunsi state mein sabse kam customers hain?
SELECT TOP 1 COUNT(*) AS Total_customer , customer_state
FROM customers
GROUP BY customer_state
ORDER BY Total_customer ASC;


-- Kaunse 10 states mein sabse zyada customers hain?
SELECT TOP 10 COUNT(*) AS Total_customer, customer_state
FROM customers
GROUP BY customer_state
ORDER BY Total_customer DESC;

-- Har state mein unique cities kitni hain?
SELECT COUNT(DISTINCT(customer_city)) AS Total_unique_city, customer_state
FROM customers
GROUP BY customer_state;

-- Kaunsi cities mein 100 se zyada customers hain?

SELECT  customer_city
FROM customers
GROUP BY customer_city
HAVING count(*) > 100;