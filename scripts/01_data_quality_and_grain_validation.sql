/*
===============================================================================
Stage 1: Data Quality & Grain Validation
===============================================================================
Database: DataWarehouseAnalytics
Purpose:
    - Verify primary key uniqueness and NULLs on dim_customers & dim_products.
    - Verify fact_sales grain (order_number, product_key).
    - Verify referential integrity (orphan customer_key and product_key checks).
    - Check NULLs, non-positive values, and sales_amount = quantity * price.
===============================================================================
*/

USE DataWarehouseAnalytics;
GO

-- 1. Key Uniqueness
SELECT
    'Customers Check' AS Validation_Name,
    CASE
        WHEN COUNT(customer_key) = COUNT(DISTINCT customer_key)
            THEN 'No duplicates'
        ELSE CAST(COUNT(customer_key) - COUNT(DISTINCT customer_key) AS VARCHAR(20)) + ' Duplicate Rows'
    END AS Duplication_Check,
    COUNT(
        CASE
            WHEN customer_key IS NULL
                THEN 1
        END
    ) AS Nulls_Check
FROM gold.dim_customers

UNION ALL

SELECT
    'Products Check' AS Validation_Name,
    CASE
        WHEN COUNT(product_key) = COUNT(DISTINCT product_key)
            THEN 'No duplicates'
        ELSE CAST(COUNT(product_key) - COUNT(DISTINCT product_key) AS VARCHAR(20)) + ' Duplicate Rows'
    END AS Duplication_Check,
    COUNT(
        CASE
            WHEN product_key IS NULL
                THEN 1
        END
    ) AS Nulls_Check
FROM gold.dim_products

UNION ALL

SELECT
    'CustomerID Check' AS Validation_Name,
    CASE
        WHEN COUNT(customer_id) = COUNT(DISTINCT customer_id)
            THEN 'No duplicates'
        ELSE CAST(COUNT(customer_id) - COUNT(DISTINCT customer_id) AS VARCHAR(20)) + ' Duplicate Rows'
    END AS Duplication_Check,
    COUNT(
        CASE
            WHEN customer_id IS NULL
                THEN 1
        END
    ) AS Nulls_Check
FROM gold.dim_customers

UNION ALL

SELECT
    'CustomerNumber Check' AS Validation_Name,
    CASE
        WHEN COUNT(customer_number) = COUNT(DISTINCT customer_number)
            THEN 'No duplicates'
        ELSE CAST(COUNT(customer_number) - COUNT(DISTINCT customer_number) AS VARCHAR(20)) + ' Duplicate Rows'
    END AS Duplication_Check,
    COUNT(
        CASE
            WHEN customer_number IS NULL
                THEN 1
        END
    ) AS Nulls_Check
FROM gold.dim_customers

UNION ALL

SELECT
    'ProductID Check' AS Validation_Name,
    CASE
        WHEN COUNT(product_id) = COUNT(DISTINCT product_id)
            THEN 'No duplicates'
        ELSE CAST(COUNT(product_id) - COUNT(DISTINCT product_id) AS VARCHAR(20)) + ' Duplicate Rows'
    END AS Duplication_Check,
    COUNT(
        CASE
            WHEN product_id IS NULL
                THEN 1
        END
    ) AS Nulls_Check
FROM gold.dim_products

UNION ALL

SELECT
    'ProductNumber Check' AS Validation_Name,
    CASE
        WHEN COUNT(product_number) = COUNT(DISTINCT product_number)
            THEN 'No duplicates'
        ELSE CAST(COUNT(product_number) - COUNT(DISTINCT product_number) AS VARCHAR(20)) + ' Duplicate Rows'
    END AS Duplication_Check,
    COUNT(
        CASE
            WHEN product_number IS NULL
                THEN 1
        END
    ) AS Nulls_Check
FROM gold.dim_products;

-- 2. Table Grain & Duplicates
SELECT
    order_number,
    product_key
FROM gold.fact_sales
GROUP BY
    order_number,
    product_key
HAVING COUNT(*) > 1;

-- 3. Referential Integrity (Orphan Keys)
SELECT
    s.customer_key
FROM gold.fact_sales AS s
LEFT JOIN gold.dim_customers AS c
    ON s.customer_key = c.customer_key
WHERE c.customer_key IS NULL

UNION ALL

SELECT
    s.product_key
FROM gold.fact_sales AS s
LEFT JOIN gold.dim_products AS p
    ON s.product_key = p.product_key
WHERE p.product_key IS NULL;

-- 4. Basic Completeness & Value Checks
SELECT
    'Order Date' AS measure,
    COUNT(*) AS [Nr. nulls]
FROM gold.fact_sales
WHERE order_date IS NULL

UNION ALL

SELECT
    'Shipping Date' AS measure,
    COUNT(*) AS [Nr. nulls]
FROM gold.fact_sales
WHERE shipping_date IS NULL

UNION ALL

SELECT
    'Due Date' AS measure,
    COUNT(*) AS [Nr. nulls]
FROM gold.fact_sales
WHERE due_date IS NULL

UNION ALL

SELECT
    'Customer Name' AS measure,
    COUNT(*) AS [Nr. nulls]
FROM gold.dim_customers
WHERE first_name IS NULL

UNION ALL

SELECT
    'Country' AS measure,
    COUNT(*) AS [Nr. nulls]
FROM gold.dim_customers
WHERE country IS NULL

UNION ALL

SELECT
    'Marital Status' AS measure,
    COUNT(*) AS [Nr. nulls]
FROM gold.dim_customers
WHERE marital_status IS NULL

UNION ALL

SELECT
    'Birthdate' AS measure,
    COUNT(*) AS [Nr. nulls]
FROM gold.dim_customers
WHERE birthdate IS NULL

UNION ALL

SELECT
    'Product Cost' AS measure,
    COUNT(*) AS [Nr. nulls]
FROM gold.dim_products
WHERE cost IS NULL;

SELECT
    'Sales Amount' AS measure,
    COUNT(*) AS [Nr. Records]
FROM gold.fact_sales
WHERE sales_amount <= 0

UNION ALL

SELECT
    'Quantity' AS measure,
    COUNT(*) AS [Nr. Records]
FROM gold.fact_sales
WHERE quantity <= 0

UNION ALL

SELECT
    'Price' AS measure,
    COUNT(*) AS [Nr. Records]
FROM gold.fact_sales
WHERE price <= 0

UNION ALL

SELECT
    'Cost' AS measure,
    COUNT(*) AS [Nr. Records]
FROM gold.dim_products
WHERE cost <= 0;

SELECT
    'price * quantity match' AS measure,
    COUNT(*) AS [Nr. Records]
FROM gold.fact_sales
WHERE sales_amount != quantity * price
    OR sales_amount IS NULL
    OR quantity IS NULL
    OR price IS NULL;
