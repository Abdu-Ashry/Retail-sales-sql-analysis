/*
===============================================================================
Stage 6: Enhanced Reporting Views
===============================================================================
Database: DataWarehouseAnalytics
Purpose:
    - Create reusable reporting views:
        1. gold.report_customers
        2. gold.report_products
    - Anchor age and recency to dataset snapshot date ('2014-01-28').
    - Use exact decimal division and distinct order/product/customer counts.
===============================================================================
*/

USE DataWarehouseAnalytics;
GO

-- =============================================================================
-- 1. Customer Report View: gold.report_customers
-- =============================================================================
DROP VIEW IF EXISTS gold.report_customers;
GO

CREATE VIEW gold.report_customers AS
WITH CTE_HelpingColumns AS (
    SELECT
        c.customer_key,
        MIN(s.order_date) AS FirstOrder,
        MAX(s.order_date) AS LastOrder,
        DATEDIFF(MONTH, MIN(s.order_date), MAX(s.order_date)) AS LifeSpan,
        ISNULL(SUM(s.sales_amount), 0) AS TotalSpending,
        COUNT(DISTINCT s.order_number) AS TotalOrders,
        ISNULL(SUM(s.quantity), 0) AS TotalQuantity,
        COUNT(DISTINCT s.product_key) AS TotalProducts
    FROM gold.dim_customers AS c
    LEFT JOIN gold.fact_sales AS s
        ON c.customer_key = s.customer_key
    WHERE s.order_date IS NOT NULL
    GROUP BY
        c.customer_key
),
CTE_CustomerSegments AS (
    SELECT
        customer_key,
        FirstOrder,
        LastOrder,
        LifeSpan,
        TotalSpending,
        TotalOrders,
        TotalQuantity,
        TotalProducts,
        CASE
            WHEN LifeSpan >= 12 AND TotalSpending > 5000 THEN 'VIP'
            WHEN LifeSpan >= 12 AND TotalSpending <= 5000 THEN 'Regular'
            ELSE 'New'
        END AS CustomerSegment
    FROM CTE_HelpingColumns
)
SELECT
    c.customer_key,
    c.customer_number,
    TRIM(CONCAT(c.first_name, ' ', c.last_name)) AS customer_name,
    CASE
        WHEN MONTH(c.birthdate) > 1 OR (MONTH(c.birthdate) = 1 AND DAY(c.birthdate) > 28)
            THEN DATEDIFF(YEAR, c.birthdate, '2014-01-28') - 1
        ELSE DATEDIFF(YEAR, c.birthdate, '2014-01-28')
    END AS age,
    CASE
        WHEN c.birthdate IS NULL THEN 'Unknown'
        WHEN (
            CASE
                WHEN MONTH(c.birthdate) > 1 OR (MONTH(c.birthdate) = 1 AND DAY(c.birthdate) > 28)
                    THEN DATEDIFF(YEAR, c.birthdate, '2014-01-28') - 1
                ELSE DATEDIFF(YEAR, c.birthdate, '2014-01-28')
            END
        ) < 20 THEN 'Under 20'
        WHEN (
            CASE
                WHEN MONTH(c.birthdate) > 1 OR (MONTH(c.birthdate) = 1 AND DAY(c.birthdate) > 28)
                    THEN DATEDIFF(YEAR, c.birthdate, '2014-01-28') - 1
                ELSE DATEDIFF(YEAR, c.birthdate, '2014-01-28')
            END
        ) BETWEEN 20 AND 29 THEN '20-29'
        WHEN (
            CASE
                WHEN MONTH(c.birthdate) > 1 OR (MONTH(c.birthdate) = 1 AND DAY(c.birthdate) > 28)
                    THEN DATEDIFF(YEAR, c.birthdate, '2014-01-28') - 1
                ELSE DATEDIFF(YEAR, c.birthdate, '2014-01-28')
            END
        ) BETWEEN 30 AND 39 THEN '30-39'
        WHEN (
            CASE
                WHEN MONTH(c.birthdate) > 1 OR (MONTH(c.birthdate) = 1 AND DAY(c.birthdate) > 28)
                    THEN DATEDIFF(YEAR, c.birthdate, '2014-01-28') - 1
                ELSE DATEDIFF(YEAR, c.birthdate, '2014-01-28')
            END
        ) BETWEEN 40 AND 49 THEN '40-49'
        ELSE '50 and above'
    END AS age_group,
    ISNULL(cs.CustomerSegment, 'New') AS customer_segment,
    cs.LastOrder AS last_order_date,
    DATEDIFF(MONTH, cs.LastOrder, '2014-01-28') AS recency,
    ISNULL(cs.TotalOrders, 0) AS total_orders,
    ISNULL(cs.TotalSpending, 0) AS total_sales,
    ISNULL(cs.TotalQuantity, 0) AS total_quantity,
    ISNULL(cs.TotalProducts, 0) AS total_products,
    ISNULL(cs.LifeSpan, 0) AS lifespan,
    CAST(ISNULL(cs.TotalSpending, 0) * 1.0 / NULLIF(cs.TotalOrders, 0) AS DECIMAL(10, 2)) AS avg_order_value,
    CAST(
        CASE
            WHEN cs.LifeSpan = 0 OR cs.LifeSpan IS NULL THEN ISNULL(cs.TotalSpending, 0)
            ELSE ISNULL(cs.TotalSpending, 0) * 1.0 / cs.LifeSpan
        END
        AS DECIMAL(10, 2)
    ) AS avg_monthly_spend
FROM gold.dim_customers AS c
LEFT JOIN CTE_CustomerSegments AS cs
    ON c.customer_key = cs.customer_key;
GO

-- =============================================================================
-- 2. Product Report View: gold.report_products
-- =============================================================================
DROP VIEW IF EXISTS gold.report_products;
GO

CREATE VIEW gold.report_products AS
WITH ProductSummary AS (
    SELECT
        p.product_key,
        MAX(s.order_date) AS last_sale_date,
        DATEDIFF(MONTH, MAX(s.order_date), '2014-01-28') AS recency_in_months,
        ISNULL(DATEDIFF(MONTH, MIN(s.order_date), MAX(s.order_date)), 0) AS lifespan,
        COUNT(DISTINCT s.order_number) AS total_orders,
        ISNULL(SUM(s.sales_amount), 0) AS total_sales,
        ISNULL(SUM(s.quantity), 0) AS total_quantity,
        COUNT(DISTINCT s.customer_key) AS total_customers,
        CAST(AVG(CAST(s.sales_amount AS DECIMAL(10, 2)) / NULLIF(s.quantity, 0)) AS DECIMAL(10, 2)) AS avg_selling_price
    FROM gold.dim_products AS p
    LEFT JOIN gold.fact_sales AS s
        ON p.product_key = s.product_key
    WHERE s.order_date IS NOT NULL OR s.order_number IS NULL
    GROUP BY
        p.product_key
)
SELECT
    p.product_key,
    p.product_name,
    p.category,
    p.subcategory,
    p.cost,
    ps.last_sale_date,
    ps.recency_in_months,
    CASE
        WHEN ps.total_sales > 50000 THEN 'High-Performer'
        WHEN ps.total_sales >= 10000 THEN 'Mid-Range'
        ELSE 'Low-Performer'
    END AS product_segment,
    ps.lifespan,
    ps.total_orders,
    ps.total_sales,
    ps.total_quantity,
    ps.total_customers,
    ps.avg_selling_price,
    CAST(ps.total_sales * 1.0 / NULLIF(ps.total_orders, 0) AS DECIMAL(10, 2)) AS avg_order_revenue,
    CAST(
        CASE
            WHEN ps.lifespan = 0 OR ps.lifespan IS NULL THEN ps.total_sales
            ELSE ps.total_sales * 1.0 / ps.lifespan
        END
        AS DECIMAL(10, 2)
    ) AS avg_monthly_revenue
FROM gold.dim_products AS p
LEFT JOIN ProductSummary AS ps
    ON p.product_key = ps.product_key;
GO
