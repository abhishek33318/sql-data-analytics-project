-- ADVANCE ANALYTICS :-
-- STEP 7. Change Over Time 

-- Analyze sales perforomance over time 
GO
SELECT DATETRUNC(MONTH,order_date) AS years,
       SUM(sales_amount) AS total_sales,
       COUNT(DISTINCT customer_key) AS total_customer,
       SUM(quantity) AS total_quantity
FROM gold.fact_sales
WHERE order_date IS NOT NULL 
GROUP BY DATETRUNC(MONTH,order_date)  
ORDER BY DATETRUNC(MONTH,order_date) 



-- STEP 8. Cumulative Analysis 



-- Calculate the total sales per month 
-- and the running total of the sales and average price over time.
GO
SELECT order_date,
       total_sales,
       SUM(total_sales) OVER(ORDER BY order_date) AS running_total, 
       AVG(avg_price) OVER(ORDER BY order_date) AS avg_price
FROM
(SELECT DATETRUNC(MONTH,order_date) AS order_date,
       SUM(sales_amount) AS total_sales,
       AVG(price) AS avg_price
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY DATETRUNC(MONTH,order_date) 
)t







-- STEP 9. Performance Analysis :


-- Analyze the yearly performance of products by comparing their sales to both 
-- the average sales performance of the product and the previous year sales ? 
GO
 WITH yearly_sales_product AS (
 SELECT YEAR(order_date) AS order_year,
        p.product_name,
        SUM(f.sales_amount) AS current_sales
 FROM gold.fact_sales f
 LEFT JOIN gold.dim_products p ON f.product_key = p.product_key 
 WHERE f.order_date IS NOT NULL
 GROUP BY YEAR(f.order_date),
          p.product_name
)

SELECT order_year,
       product_name,
       current_sales,
       AVG(current_sales) OVER(PARTITION BY product_name) AS avg_sales,
       current_sales - AVG(current_sales) OVER(PARTITION BY product_name) AS diff_avg,
       CASE WHEN current_sales - AVG(current_sales) OVER(PARTITION BY product_name) < 0 THEN 'Below Avg'
            WHEN current_sales - AVG(current_sales) OVER(PARTITION BY product_name) > 0 THEN 'Above Avg'
            ELSE 'Avg'
       END AS Avg_change,
       LAG(current_sales) OVER(PARTITION BY product_name ORDER BY order_year) AS previous_sales,
       current_sales - LAG(current_sales) OVER(PARTITION BY product_name ORDER BY order_year) AS diff_previous,
       CASE WHEN current_sales - LAG(current_sales) OVER(PARTITION BY product_name ORDER BY order_year) > 0 THEN 'Increasing'
            WHEN current_sales - LAG(current_sales) OVER(PARTITION BY product_name ORDER BY order_year) < 0 then 'Decreasing'
            ELSE 'Constant'
       END AS YoY_change
FROM yearly_sales_product
ORDER BY product_name, order_year










-- STEP 10. Part- to - Whole Analysis




-- Which categories contribute the most to overall sales ? 
GO
WITH category_sales AS(
SELECT p.category,  
       SUM(sales_amount) AS total_sales
FROM gold.fact_sales f 
JOIN gold.dim_products p ON f.product_key = p.product_key
GROUP BY p.category
) 
SELECT category,
       total_sales,
       SUM(total_sales) OVER() AS overall_sales,
       CONCAT(CAST(total_sales * 100.0 / SUM(total_sales) OVER () AS DECIMAL(5,2)), '%') AS pct_share
FROM category_sales
ORDER BY total_sales DESC;









-- STEP 11. Data Segmentation 



-- Segment products into cost ranges and count how many products fall into each segment 
--  need of 1. make segment of cost 2. then count product which fall into each segment 
GO
WITH product_segment AS(
SELECT product_key,
       product_name, 
       cost,
       CASE WHEN cost < 100 THEN 'Below 100'
            WHEN cost BETWEEN 100 AND 500 THEN '100-500'
            WHEN cost  BETWEEN 500 AND 1000 THEN '500-1000'
            ELSE 'Above 1000'
       END cost_segment 
FROM gold.dim_products
)

SELECT cost_segment, 
       COUNT(product_key) AS total_product 
FROM product_segment 
GROUP BY cost_segment
ORDER BY total_product DESC;



-- Group Customers into three segments based on their spending behaviour , 
-- 1. VIP :- at least 12 month of history and spending more than 5000 euro 
-- 2. Regular :- at least 12 month of history but spending 5000 euro or less.
-- 3. New: - lifespan less than 12 months. 
-- AND FIND THE TOTAL NUMBER OF CUSTOEMRS BY EACH GROUP .
GO
WITH customer_spending AS(
SELECT c.customer_key,
       SUM(sales_amount) AS total_spending,
       MIN(order_date) AS first_order,
       MAX(order_date) AS last_order,
       DATEDIFF(MONTH,MIN(order_date),MAX(order_date)) AS lifespan
FROM gold.fact_sales f 
LEFT JOIN gold.dim_customers c ON f.customer_key = c.customer_key 
GROUP BY c.customer_key
)

SELECT customer_segment,
       COUNT(customer_key) AS total_customer
FROM (SELECT customer_key,
       CASE WHEN lifespan >= 12 AND total_spending > 5000 THEN 'VIP'
            WHEN lifespan >= 12 AND total_spending < 5000 THEN 'Regular'
            ELSE 'New'
       END AS customer_segment 
FROM customer_spending
)t
GROUP BY customer_segment
ORDER BY total_customer DESC;

GO


























