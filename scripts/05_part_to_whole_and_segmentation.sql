/*
===============================================================================
Stage 5: Part-to-Whole & Data Segmentation
===============================================================================
Database: DataWarehouseAnalytics
Purpose:
    - Measure each product category's share of total company sales.
    - Segment products into cost tiers.
    - Segment customers into VIP, Regular, and New based on lifespan and spend.
===============================================================================
*/

USE DataWarehouseAnalytics;
GO

-- 1. Part-to-Whole Analysis
SELECT
    p.category,
    SUM(s.sales_amount) AS category_sales,
    (SELECT SUM(sales_amount) FROM gold.fact_sales) AS total_sales,
    CAST(ISNULL(SUM(s.sales_amount * 1.0), 0) / (SELECT SUM(sales_amount) FROM gold.fact_sales) * 100.0 AS DECIMAL(10, 2)) AS pct_of_total
FROM gold.dim_products AS p
LEFT JOIN gold.fact_sales AS s
    ON p.product_key = s.product_key
GROUP BY
    p.category
ORDER BY
    category_sales DESC;
GO

-- 2. Product Cost Segmentation
WITH CTE_Cost_Segmentation AS (
    SELECT
        cost,
        CASE
            WHEN cost < 100 THEN 'Below 100'
            WHEN cost >= 100 AND cost <= 500 THEN '100-500'
            WHEN cost > 500 AND cost <= 1000 THEN '500-1000'
            ELSE 'Above 1000'
        END AS CostSegmentation
    FROM gold.dim_products
)
SELECT
    CostSegmentation,
    COUNT(CostSegmentation) AS [Nr.Products]
FROM CTE_Cost_Segmentation
GROUP BY
    CostSegmentation
ORDER BY
    [Nr.Products] DESC;
GO

-- 3. Customer Spending Segmentation
WITH CTE_HelpingColumns AS (
    SELECT
        c.customer_key,
        MIN(s.order_date) AS FirstOrder,
        MAX(s.order_date) AS LastOrder,
        DATEDIFF(MONTH, MIN(s.order_date), MAX(s.order_date)) AS LifeSpan,
        SUM(s.sales_amount) AS TotalSpending
    FROM gold.fact_sales AS s
    LEFT JOIN gold.dim_customers AS c
        ON s.customer_key = c.customer_key
    GROUP BY
        c.customer_key
),
CTE_CustomerSegments AS (
    SELECT
        customer_key,
        TotalSpending,
        LifeSpan,
        CASE
            WHEN LifeSpan >= 12 AND TotalSpending > 5000 THEN 'VIP'
            WHEN LifeSpan >= 12 AND TotalSpending <= 5000 THEN 'Regular'
            ELSE 'New'
        END AS CustomerSegments
    FROM CTE_HelpingColumns
)
SELECT
    CustomerSegments,
    COUNT(CustomerSegments) AS [Nr.Customers]
FROM CTE_CustomerSegments
GROUP BY
    CustomerSegments
ORDER BY
    [Nr.Customers] DESC;
GO
