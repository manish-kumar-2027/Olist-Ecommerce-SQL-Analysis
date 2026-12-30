-- Find the total number of customer reviews.
SELECT COUNT(*) AS Total_customer_review 
FROM order_reviews;

-- Find the average customer review score.

SELECT AVG(review_score) AS Avearge_customer_review
FROM order_reviews;

-- Find the total number of reviews for each rating score (1 to 5)
SELECT review_score,COUNT(*) AS Total_review
FROM order_reviews
GROUP BY review_score
ORDER BY review_score DESC;

-- Find the percentage of 1-star reviews out of total reviews.
SELECT 
	SUM(CASE
			WHEN review_score = 1 THEN 1
			ELSE 0
			END)* 100.0/ COUNT(*) AS '1-star_review_percentage'
FROM order_reviews;

-- Positive Review Percentage (4-star and 5-star).

SELECT
    SUM(CASE
            WHEN review_score IN (4,5) THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*) AS Positive_review_percentage
FROM order_reviews;

-- Find the total number of negative reviews (1-star and 2-star).

SELECT
    SUM(CASE
            WHEN review_score IN (1,2) THEN 1
            ELSE 0
        END) AS Total_negative_reviews
FROM order_reviews;

-- Find the average review score for each order status.

SELECT o.order_status,AVG(ore.review_score) AS Average_score
FROM orders AS o
JOIN order_reviews AS ore
ON o.order_id = ore.order_id
GROUP BY o.order_status;


-- Find the number of reviews for each review creation month.
SELECT 
    COUNT(*) AS Number_review,
    YEAR(review_creation_date) AS YEAR_Review,
    MONTH(review_creation_date) AS MONTH_Review
FROM order_reviews
GROUP BY YEAR(review_creation_date),MONTH(review_creation_date)
ORDER BY YEAR_Review, MONTH_Review;

-- Find the top 10 orders with the lowest review scores.
SELECT TOP 10 order_id, review_score
FROM order_reviews
ORDER BY review_score;

-- Find the top 10 orders with the highest review scores.

SELECT TOP 10 order_id, review_score
FROM order_reviews
ORDER BY review_score DESC;










