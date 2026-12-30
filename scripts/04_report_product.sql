/*
===============================================================================
Product Report
===============================================================================
Purpose:
    - This report consolidates key product metrics and behaviors.

Highlights:
    1. Gathers essential fields such as product name, category, subcategory, and cost.
    2. Segments products by revenue to identify High-Performers, Mid-Range, or Low-Performers.
    3. Aggregates product-level metrics:
       - total orders
       - total sales
       - total quantity sold
       - total customers (unique)
       - lifespan (in months)
    4. Calculates valuable KPIs:
       - recency (months since last sale)
       - average order revenue (AOR)
       - average monthly revenue
===============================================================================
*/
CREATE VIEW product_report AS
GO
-- 1. Base Query :- retrive core columns from table 
WITH base_query AS(
SELECT p.product_name,
       f.order_number,
       f.product_key,
       f.customer_key,
       f.order_date,
       f.sales_amount,
       f.quantity,
       p.category,
       p.subcategory,
       p.cost
FROM gold.fact_sales f 
LEFT JOIN gold.dim_products p ON f.product_key = p.product_key 
WHERE f.order_date IS NOT NULL
),
product_aggregation AS(
-- 2. Product Aggregation 
SELECT product_name,
       product_key,
       category,
       subcategory,
       cost,
       COUNT(DISTINCT order_number) AS total_order,
       SUM(sales_amount) AS total_sales,
       SUM(quantity) AS total_quantity,
       COUNT(DISTINCT customer_key) AS total_customers,
       ROUND(AVG(CAST(sales_amount AS FLOAT) / NULLIF(quantity, 0)), 1) AS avg_selling_price,
       DATEDIFF(MONTH,MIN(order_date),MAX(order_date)) AS lifespan,
       MAX(order_date) AS last_order_date 
FROM base_query
GROUP BY product_name,
         product_key,
         category,
         subcategory,
         cost
)
-- final query 

SELECT  product_name,
        product_key,
        category,
        subcategory,
        cost,
        total_order,
        total_sales,
        last_order_date,
        --Segments products by revenue to identify High-Performers, Mid-Range, or Low-Performers
        CASE WHEN total_sales > 50000 THEN'High Performer'
             WHEN total_sales >= 10000 THEN 'Mid Performer'
             ELSE 'Low Performer'
        END AS product_segment,
         -- recency (months since last sale)
         DATEDIFF(MONTH,last_order_date,GETDATE()) AS recency,
         -- average order revenue (AOR)
         -- means total sales / total orders
        CASE WHEN total_order = 0 THEN 0 
              ELSE total_sales / total_order
        END AS avg_order_revenue,
        -- Average Monthly Revenue 
        -- total_sales / lifespan 
        CASE WHEN lifespan = 0 THEN total_sales
             ELSE total_sales / lifespan
        END AS avg_monthly_revenue,
        total_quantity,
        total_customers,
        avg_selling_price,
        lifespan    
FROM product_aggregation
GROUP BY product_name,
        product_key,
        category,
        subcategory,
        cost,
        total_order,
        total_quantity,
        total_customers,
        lifespan, 
        total_sales,
        last_order_date,
        avg_selling_price
GO
SELECT *
FROM product_report

