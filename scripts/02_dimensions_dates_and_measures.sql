/*
===============================================================================
Stage 2: Dimensions, Date Range & Core Measures Exploration
===============================================================================
Database: DataWarehouseAnalytics
Purpose:
    - Explore distinct values across customer and product dimensions.
    - Inspect products with non-positive cost.
    - Determine date boundaries and spans for orders, shipping, due dates, and customers.
    - Calculate core business KPIs (sales, quantity, price, orders, products, customers).
===============================================================================
*/

USE DataWarehouseAnalytics;
GO

-- 1. Dimensions Exploration
SELECT DISTINCT
    country
FROM gold.dim_customers;

SELECT DISTINCT
    marital_status
FROM gold.dim_customers;

SELECT DISTINCT
    gender
FROM gold.dim_customers;

SELECT DISTINCT
    category
FROM gold.dim_products;

SELECT DISTINCT
    subcategory
FROM gold.dim_products;

SELECT DISTINCT
    product_line
FROM gold.dim_products;

SELECT DISTINCT
    maintenance
FROM gold.dim_products;

SELECT
    product_key,
    product_name,
    category,
    cost
FROM gold.dim_products
WHERE cost <= 0;

-- 2. Date Range Exploration
SELECT
    MIN(order_date) AS [Earliest Order Date],
    MAX(order_date) AS [Latest Order Date],
    DATEDIFF(MONTH, MIN(order_date), MAX(order_date)) AS OrderDateSpan,
    MIN(shipping_date) AS [Earliest Shipping Date],
    MAX(shipping_date) AS [Latest Shipping Date],
    DATEDIFF(MONTH, MIN(shipping_date), MAX(shipping_date)) AS ShippingDateSpan,
    MIN(due_date) AS [Earliest Due Date],
    MAX(due_date) AS [Latest Due Date],
    DATEDIFF(MONTH, MIN(due_date), MAX(due_date)) AS DueDateSpan
FROM gold.fact_sales;

SELECT
    MIN(birthdate) AS [Earliest BirthDate],
    MAX(birthdate) AS [Latest BirthDate],
    DATEDIFF(YEAR, MIN(birthdate), GETDATE()) AS [Oldest Customer],
    DATEDIFF(YEAR, MAX(birthdate), GETDATE()) AS [Youngest Customer],
    MIN(create_date) AS [Earliest CreateDate],
    MAX(create_date) AS [Latest CreateDate]
FROM gold.dim_customers;

-- 3. Core Business Measures
SELECT
    'Total Sales' AS [Measure Name],
    SUM(sales_amount) AS [Measure Value]
FROM gold.fact_sales

UNION ALL

SELECT
    'Total Quantity Sold' AS [Measure Name],
    SUM(quantity) AS [Measure Value]
FROM gold.fact_sales

UNION ALL

SELECT
    'Average Selling Price' AS [Measure Name],
    CAST(AVG(price * 1.0) AS DECIMAL(10, 2)) AS [Measure Value]
FROM gold.fact_sales

UNION ALL

SELECT
    'Total Distinct Orders' AS [Measure Name],
    COUNT(DISTINCT order_number) AS [Measure Value]
FROM gold.fact_sales

UNION ALL

SELECT
    'Total Products' AS [Measure Name],
    COUNT(DISTINCT product_key) AS [Measure Value]
FROM gold.dim_products

UNION ALL

SELECT
    'Total Customers' AS [Measure Name],
    COUNT(DISTINCT customer_key) AS [Measure Value]
FROM gold.dim_customers

UNION ALL

SELECT
    'Active Customers' AS [Measure Name],
    COUNT(DISTINCT customer_key) AS [Measure Value]
FROM gold.fact_sales;
