/*
===============================================================================
Stage 7 (Task 7.1): Product Category & Subcategory Profitability Analysis
===============================================================================
Database: DataWarehouseAnalytics
Purpose:
    - Evaluate total revenue, total cost (quantity * unit cost), gross profit,
      gross margin percentage, and unit volume across all product categories
      and subcategories.
===============================================================================
*/

USE DataWarehouseAnalytics;
GO

SELECT
    p.category,
    p.subcategory,
    ISNULL(SUM(s.sales_amount), 0) AS [Total revenue],
    SUM(ISNULL(p.cost * s.quantity, 0)) AS [Total cost],
    ISNULL(SUM(s.sales_amount), 0) - SUM(ISNULL(p.cost * s.quantity, 0)) AS [Gross profit],
    CAST(
        ISNULL(SUM(s.sales_amount) - SUM(ISNULL(p.cost * s.quantity, 0)), 0) * 100.0
        / NULLIF(SUM(s.sales_amount), 0)
        AS DECIMAL(10, 2)
    ) AS [Gross margin percentage],
    ISNULL(SUM(s.quantity), 0) AS [Total Quantity]
FROM gold.dim_products AS p
LEFT JOIN gold.fact_sales AS s
    ON p.product_key = s.product_key
GROUP BY
    p.category,
    p.subcategory
ORDER BY
    [Gross margin percentage] DESC;
GO

/*
Key Findings:
- 12 of 17 active subcategories achieve >60% gross margin (led by Clothing & Accessories),
  while Bikes average ~36-44% margin and Jerseys/Caps trail at ~22-23%.
- Despite lower margin %, Bikes drive the vast majority of actual profit dollars
  (Road Bikes: ~$5.30M, Mountain Bikes: ~$4.35M, Touring Bikes: ~$1.45M), whereas
  Socks (highest margin at 66.55%) generates ~$3.4K in gross profit.
- 20 subcategories (primarily Components and NULL-category items) have 0 sales,
  resulting in 0 revenue, 0 cost, 0 profit, and NULL margin %.
*/
