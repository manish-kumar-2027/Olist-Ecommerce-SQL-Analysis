
/*
Find out how many customers have placed:
- Only 1 order.
- 2–3 orders.
- More than 3 orders.

*/

WITH Total_order AS 
(
SELECT c.customer_unique_id,
    COUNT(DISTINCT(o.order_id)) AS Total_orders
FROM orders AS o
JOIN customers AS c
ON o.customer_id = c.customer_id
GROUP BY c.customer_unique_id
), 
category AS
(
SELECT 
    customer_unique_id,
    CASE 
        WHEN Total_orders = 1 THEN 'ONLY 1 ORDER'
        WHEN Total_orders BETWEEN 2 AND 3 THEN '2-3 ORDER'
        WHEN Total_orders > 3 THEN 'MORE THAN 3 ORDERS'
    END AS Order_category
FROM Total_order
)
SELECT
Order_category,
COUNT(*) AS Total_customers
FROM category
GROUP BY Order_category
ORDER BY Total_customers DESC;


-- Find the repeat customers and calculate their percentage among total unique customers.


WITH Customer_orders AS
(
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS Total_orders
    FROM customers AS c
    JOIN orders AS o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
),
Customer_summary AS
(
    SELECT
        COUNT(*) AS Total_customers,
        SUM(CASE
            WHEN Total_orders > 1 THEN 1
            ELSE 0
        END) AS Repeat_customers
    FROM Customer_orders
)
SELECT
    Total_customers,
    Repeat_customers,
    ROUND(
        Repeat_customers * 100.0 / Total_customers, 2
    ) AS Repeat_customer_percentage
FROM Customer_summary;

-- Identify the top 10 repeat customers based on their total number of orders.

SELECT
    TOP 10 c.customer_unique_id,
    COUNT(DISTINCT o.order_id) AS Total_orders
FROM customers AS c
JOIN orders AS o
    ON c.customer_id = o.customer_id
GROUP BY c.customer_unique_id
HAVING COUNT(DISTINCT o.order_id) >1
ORDER BY Total_orders DESC;


-- Find customers who placed their second order within 30 days of their first order.

WITH Customer_Order_Rank AS
(
    SELECT
        c.customer_unique_id,
        o.order_id,
        o.order_purchase_timestamp,
        ROW_NUMBER() OVER (
            PARTITION BY c.customer_unique_id
            ORDER BY o.order_purchase_timestamp
        ) AS Order_rank
    FROM customers AS c
    JOIN orders AS o
        ON c.customer_id = o.customer_id
),
First_Second_Order AS
(
    SELECT
        customer_unique_id,
        MIN(CASE
            WHEN Order_rank = 1
            THEN order_purchase_timestamp
        END) AS First_order_date,

        MIN(CASE
            WHEN Order_rank = 2
            THEN order_purchase_timestamp
        END) AS Second_order_date
    FROM Customer_Order_Rank
    WHERE Order_rank <= 2
    GROUP BY customer_unique_id
)
SELECT
    customer_unique_id,
    First_order_date,
    Second_order_date,
    DATEDIFF(DAY, First_order_date, Second_order_date)
        AS Days_difference
FROM First_Second_Order
WHERE Second_order_date IS NOT NULL
  AND DATEDIFF(DAY, First_order_date, Second_order_date) <= 30
ORDER BY Days_difference DESC;

-- Total customers mein se kitne percentage customers ne first order ke 30 days ke andar second order place kiya?

WITH Customer_Order_Rank AS
(
    SELECT
        c.customer_unique_id,
        o.order_purchase_timestamp,
        ROW_NUMBER() OVER (
            PARTITION BY c.customer_unique_id
            ORDER BY o.order_purchase_timestamp
        ) AS Order_rank
    FROM customers AS c
    JOIN orders AS o
        ON c.customer_id = o.customer_id
),
First_Second_Order AS
(
    SELECT
        customer_unique_id,
        MIN(CASE
            WHEN Order_rank = 1
            THEN order_purchase_timestamp
        END) AS First_order_date,

        MIN(CASE
            WHEN Order_rank = 2
            THEN order_purchase_timestamp
        END) AS Second_order_date
    FROM Customer_Order_Rank
    WHERE Order_rank <= 2
    GROUP BY customer_unique_id
),
Customer_Summary AS
(
    SELECT
        COUNT(*) AS Total_customers,
        SUM(
            CASE
                WHEN Second_order_date IS NOT NULL
                 AND DATEDIFF(DAY, First_order_date, Second_order_date) <= 30
                THEN 1
                ELSE 0
            END
        ) AS Customers_within_30_days
    FROM First_Second_Order
)
SELECT
    Total_customers,
    Customers_within_30_days,
    ROUND(
        Customers_within_30_days * 100.0 / Total_customers, 2
    ) AS Second_purchase_within_30_days_percentage
FROM Customer_Summary;


-- Ismein hum identify karenge ki har unique customer ne apne lifetime mein total kitni payment ki hai.

SELECT
    TOP 10 c.customer_unique_id,
    SUM(op.payment_value) AS Total_payment
FROM customers AS c
JOIN orders AS o
ON c.customer_id = o.customer_id
JOIN order_payments AS op
ON o.order_id = op.order_id
GROUP BY c.customer_unique_id
ORDER BY Total_payment DESC;

-- Calculate Average Customer Lifetime Value (Average CLV) across all unique customers.
WITH Customer_CLV AS
(
SELECT
    c.customer_unique_id,
    SUM(op.payment_value) AS Total_payment
FROM customers AS c
JOIN orders AS o
ON c.customer_id = o.customer_id
JOIN order_payments AS op
ON o.order_id = op.order_id
GROUP BY c.customer_unique_id
)
SELECT 
    COUNT(*) AS TOTAL_UNIQUE_CUSTOMERS,
    ROUND(AVG(Total_payment), 2) AS AVERAGE_CLV
    
FROM Customer_CLV;
 
 /*
 Customers ko unki lifetime spending ke basis par 3 categories mein divide karna hai:
- High Value: Above R$500
- Medium Value: R$200–R$500
- Low Value: Below R$200
 */ 

SELECT
    c.customer_unique_id,
    SUM(op.payment_value) AS Total_payment,
    CASE
        WHEN SUM(op.payment_value) > 500 THEN 'HIGH VALUE'
        WHEN SUM(op.payment_value) BETWEEN 200 AND 500 THEN 'MEDIUM VALUE'
        WHEN SUM(op.payment_value) < 200 THEN 'LOW VALUE'
        END AS Categories
FROM customers AS c
JOIN orders AS o
ON c.customer_id = o.customer_id
JOIN order_payments AS op
ON o.order_id = op.order_id
GROUP BY c.customer_unique_id;

-- Ab calculate karo ki High Value, Medium Value aur Low Value categories mein kitne unique customers hain.
WITH UNIQUE_CUSTOMER AS
(
SELECT
    c.customer_unique_id,
    SUM(op.payment_value) AS Total_payment,
    CASE
        WHEN SUM(op.payment_value) > 500 THEN 'HIGH VALUE'
        WHEN SUM(op.payment_value) BETWEEN 200 AND 500 THEN 'MEDIUM VALUE'
        WHEN SUM(op.payment_value) < 200 THEN 'LOW VALUE'
        END AS Categories
FROM customers AS c
JOIN orders AS o
ON c.customer_id = o.customer_id
JOIN order_payments AS op
ON o.order_id = op.order_id
GROUP BY c.customer_unique_id
)
SELECT Categories,COUNT(*) AS unique_customer
FROM UNIQUE_CUSTOMER
GROUP BY Categories;

/*
Find the monthly repeat customer rate.

Ismein identify karna hai ki har month 
kitne customers ne purchase kiya aur unmein se 
kitne returning customers the.
*/


WITH Customer_first_order AS
(
SELECT 
    c.customer_unique_id,
    o.order_id,
    o.order_purchase_timestamp,
    MIN(o.order_purchase_timestamp) OVER (
    PARTITION BY c.customer_unique_id
    ) AS First_order_date
FROM customers AS c
JOIN orders AS o
ON c.customer_id = o.customer_id
),
Monthly_customer AS
(
SELECT 
    DISTINCT(customer_unique_id),
    YEAR(order_purchase_timestamp) AS Order_year,
    MONTH(order_purchase_timestamp) AS Order_month,
    CASE 
        WHEN YEAR(order_purchase_timestamp) > YEAR(First_order_date)
        OR ( YEAR(order_purchase_timestamp) = YEAR(First_order_date)
        AND MONTH(order_purchase_timestamp) > MONTH(First_order_date)
        ) THEN 1
            ELSE 0
            END AS Is_returning_customer


FROM Customer_first_order
)
SELECT 
    Order_year,
    Order_month,
    COUNT(*) AS Total_customers,

    SUM(Is_returning_customer) AS Returning_customers,

    ROUND(
        SUM(Is_returning_customer) * 100.0 / COUNT(*),
        2
    ) AS Repeat_customer_rate

FROM Monthly_Customer
GROUP BY Order_year, Order_month
ORDER BY Order_year, Order_month;


-- Identify the customers who have not placed any order in the last 6 months of the dataset.

WITH Last_Order_Date AS
(
    SELECT
        MAX(order_purchase_timestamp) AS Latest_date
    FROM orders
),
Customer_Last_Purchase AS
(
    SELECT
        c.customer_unique_id,
        MAX(o.order_purchase_timestamp) AS Last_purchase_date
    FROM customers AS c
    JOIN orders AS o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
)
SELECT
    clp.customer_unique_id,
    clp.Last_purchase_date,
    DATEDIFF(
        DAY,
        clp.Last_purchase_date,
        lod.Latest_date
    ) AS Days_since_last_purchase
FROM Customer_Last_Purchase AS clp
CROSS JOIN Last_Order_Date AS lod
WHERE clp.Last_purchase_date < DATEADD(MONTH, -6, lod.Latest_date)
ORDER BY clp.Last_purchase_date;

-- Calculate the total number of inactive customers.

WITH Last_Order_Date AS
(
    SELECT
        MAX(order_purchase_timestamp) AS Latest_date
    FROM orders
),
Customer_Last_Purchase AS
(
    SELECT
        c.customer_unique_id,
        MAX(o.order_purchase_timestamp) AS Last_purchase_date
    FROM customers AS c
    JOIN orders AS o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
)
SELECT
    COUNT(*) AS Total_Inactive_Customers
FROM Customer_Last_Purchase AS clp
CROSS JOIN Last_Order_Date AS lod
WHERE clp.Last_purchase_date < DATEADD(MONTH, -6, lod.Latest_date);

-- Calculate the percentage of inactive customers among all unique customers.

WITH Last_Order_Date AS
(
    SELECT
        MAX(order_purchase_timestamp) AS Latest_date
    FROM orders
),
Customer_Last_Purchase AS
(
    SELECT
        c.customer_unique_id,
        MAX(o.order_purchase_timestamp) AS Last_purchase_date
    FROM customers AS c
    JOIN orders AS o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
),
Customer_Summary AS
(
    SELECT
        COUNT(*) AS Total_customers,
        SUM(
            CASE
                WHEN clp.Last_purchase_date <
                     DATEADD(MONTH, -6, lod.Latest_date)
                THEN 1
                ELSE 0
            END
        ) AS Inactive_customers
    FROM Customer_Last_Purchase AS clp
    CROSS JOIN Last_Order_Date AS lod
)
SELECT
    Total_customers,
    Inactive_customers,
    ROUND(
        Inactive_customers * 100.0 / Total_customers, 2
    ) AS Inactive_customer_percentage
FROM Customer_Summary;

-- Ismein hum customers ko unke first purchase month ke basis par group karke unka monthly retention track karenge.
WITH Customer_First_Order AS
(
    SELECT
        c.customer_unique_id,
        MIN(o.order_purchase_timestamp) AS First_order_date
    FROM customers AS c
    JOIN orders AS o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
),
Customer_Cohort AS
(
    SELECT
        customer_unique_id,
        DATEFROMPARTS(
            YEAR(First_order_date),
            MONTH(First_order_date),
            1
        ) AS Cohort_month
    FROM Customer_First_Order
),
Customer_Activity AS
(
    SELECT DISTINCT
        c.customer_unique_id,
        DATEFROMPARTS(
            YEAR(o.order_purchase_timestamp),
            MONTH(o.order_purchase_timestamp),
            1
        ) AS Activity_month
    FROM customers AS c
    JOIN orders AS o
        ON c.customer_id = o.customer_id
),
Cohort_Retention AS
(
    SELECT
        cc.Cohort_month,
        ca.Activity_month,
        DATEDIFF(
            MONTH,
            cc.Cohort_month,
            ca.Activity_month
        ) AS Month_number,
        COUNT(DISTINCT cc.customer_unique_id) AS Retained_customers
    FROM Customer_Cohort AS cc
    JOIN Customer_Activity AS ca
        ON cc.customer_unique_id = ca.customer_unique_id
    GROUP BY
        cc.Cohort_month,
        ca.Activity_month
),
Cohort_Size AS
(
    SELECT
        Cohort_month,
        COUNT(*) AS Total_customers
    FROM Customer_Cohort
    GROUP BY Cohort_month
)
SELECT
    cr.Cohort_month,
    cr.Month_number,
    cs.Total_customers,
    cr.Retained_customers,
    ROUND(
        cr.Retained_customers * 100.0 / cs.Total_customers,
        2
    ) AS Retention_percentage
FROM Cohort_Retention AS cr
JOIN Cohort_Size AS cs
    ON cr.Cohort_month = cs.Cohort_month
ORDER BY
    cr.Cohort_month,
    cr.Month_number;