/*
===============================================================================
Stage 4: Time-Series, Cumulative & Performance Analysis
===============================================================================
Database: DataWarehouseAnalytics
Purpose:
    - Analyze monthly sales, customer, and quantity trends over time.
    - Compute cumulative running total of monthly sales and moving average price.
    - Evaluate yearly product performance vs. product average and prior year.
===============================================================================
*/

USE DataWarehouseAnalytics;
GO

-- 1. Change Over Time
SELECT
    DATETRUNC(MONTH, order_date) AS [month],
    SUM(sales_amount) AS TotalSales,
    COUNT(DISTINCT customer_key) AS TotalCustomers,
    SUM(quantity) AS TotalQuantity
FROM gold.fact_sales
WHERE DATETRUNC(MONTH, order_date) IS NOT NULL
GROUP BY
    DATETRUNC(MONTH, order_date)
ORDER BY
    DATETRUNC(MONTH, order_date);

-- 2. Cumulative Analysis
SELECT
    DATETRUNC(MONTH, order_date) AS [month],
    SUM(SUM(sales_amount)) OVER (ORDER BY DATETRUNC(MONTH, order_date) ASC) AS [Running total of monthly sales],
    CAST(AVG(AVG(price * 1.0)) OVER (ORDER BY DATETRUNC(MONTH, order_date) ASC) AS DECIMAL(10, 2)) AS [moving average of monthly price]
FROM gold.fact_sales
WHERE DATETRUNC(MONTH, order_date) IS NOT NULL
GROUP BY
    DATETRUNC(MONTH, order_date)
ORDER BY
    DATETRUNC(MONTH, order_date) ASC;
GO

-- 3. Product Performance (Year-over-Year & vs. Average)
WITH CTE_YearlySales AS (
    SELECT
        YEAR(s.order_date) AS [year],
        p.product_name,
        SUM(s.sales_amount) AS YearlySales
    FROM gold.fact_sales AS s
    LEFT JOIN gold.dim_products AS p
        ON p.product_key = s.product_key
    WHERE s.order_date IS NOT NULL
    GROUP BY
        YEAR(s.order_date),
        p.product_name
),
yearlysalessummary AS (
    SELECT
        [year],
        product_name,
        YearlySales,
        AVG(YearlySales) OVER (PARTITION BY product_name) AS [Average Yearly Sales],
        LAG(YearlySales) OVER (PARTITION BY product_name ORDER BY [year]) AS prev_year_sales
    FROM CTE_YearlySales
)
SELECT
    [year],
    product_name,
    YearlySales,
    [Average Yearly Sales],
    YearlySales - [Average Yearly Sales] AS diff_from_avg,
    CASE
        WHEN YearlySales > [Average Yearly Sales] THEN 'Above Avg'
        WHEN YearlySales < [Average Yearly Sales] THEN 'Below Avg'
        ELSE 'Avg'
    END AS avg_flag,
    prev_year_sales,
    YearlySales - prev_year_sales AS yoy_diff,
    CASE
        WHEN prev_year_sales IS NULL THEN 'First Year'
        WHEN YearlySales > prev_year_sales THEN 'Increase'
        WHEN YearlySales < prev_year_sales THEN 'Decrease'
        ELSE 'No Change'
    END AS yoy_flag
FROM yearlysalessummary
ORDER BY
    product_name,
    [year];
