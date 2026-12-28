/*
===============================================================================
Stage 3: Magnitude & Ranking Analysis
===============================================================================
Database: DataWarehouseAnalytics
Purpose:
    - Measure customer distribution by country and gender.
    - Measure product count and exact average cost by category.
    - Analyze total revenue and quantity across category and country.
    - Identify top 5 / bottom 5 products, top 10 customers, and fewest-order customers.
===============================================================================
*/

USE DataWarehouseAnalytics;
GO

-- 1. Magnitude by Dimension
SELECT
    country,
    gender,
    COUNT(customer_key) AS TotalCustomers
FROM gold.dim_customers
GROUP BY
    country,
    gender
ORDER BY
    country DESC,
    gender DESC;

SELECT
    category,
    COUNT(product_key) AS TotalProducts,
    CAST(AVG(cost * 1.0) AS DECIMAL(10, 2)) AS AverageCost
FROM gold.dim_products
GROUP BY
    category
ORDER BY
    category DESC;

SELECT
    p.category,
    c.country,
    SUM(s.sales_amount) AS TotalRevenue,
    SUM(s.quantity) AS TotalQuantity
FROM gold.fact_sales AS s
LEFT JOIN gold.dim_products AS p
    ON s.product_key = p.product_key
LEFT JOIN gold.dim_customers AS c
    ON s.customer_key = c.customer_key
GROUP BY
    p.category,
    c.country
ORDER BY
    p.category,
    c.country;

-- 2. Ranking
SELECT TOP 5
    p.product_name,
    SUM(s.sales_amount) AS TotalRevenue,
    RANK() OVER (ORDER BY SUM(s.sales_amount) DESC) AS Top5
FROM gold.fact_sales AS s
LEFT JOIN gold.dim_products AS p
    ON s.product_key = p.product_key
GROUP BY
    p.product_name
ORDER BY
    SUM(s.sales_amount) DESC;

SELECT TOP 5
    p.product_name,
    SUM(s.sales_amount) AS TotalRevenue,
    RANK() OVER (ORDER BY SUM(s.sales_amount) ASC) AS Bottom5
FROM gold.fact_sales AS s
LEFT JOIN gold.dim_products AS p
    ON s.product_key = p.product_key
GROUP BY
    p.product_name
ORDER BY
    SUM(s.sales_amount) ASC;

SELECT TOP 10
    c.customer_key,
    TRIM(CONCAT(c.first_name, ' ', c.last_name)) AS CustomerName,
    SUM(s.sales_amount) AS TotalRevenue,
    RANK() OVER (ORDER BY SUM(s.sales_amount) DESC) AS Top10
FROM gold.fact_sales AS s
LEFT JOIN gold.dim_customers AS c
    ON s.customer_key = c.customer_key
GROUP BY
    c.customer_key,
    TRIM(CONCAT(c.first_name, ' ', c.last_name))
ORDER BY
    SUM(s.sales_amount) DESC;

SELECT TOP 3
    c.customer_key,
    TRIM(CONCAT(c.first_name, ' ', c.last_name)) AS CustomerName,
    COUNT(DISTINCT s.order_number) AS TotalOrders,
    RANK() OVER (ORDER BY COUNT(DISTINCT s.order_number) ASC) AS fewest3
FROM gold.fact_sales AS s
LEFT JOIN gold.dim_customers AS c
    ON s.customer_key = c.customer_key
GROUP BY
    c.customer_key,
    TRIM(CONCAT(c.first_name, ' ', c.last_name))
ORDER BY
    TotalOrders ASC;
