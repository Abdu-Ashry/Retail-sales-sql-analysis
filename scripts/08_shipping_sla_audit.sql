/*
===============================================================================
Stage 7 (Task 7.2): Shipping SLA & Delivery Performance Audit
===============================================================================
Database: DataWarehouseAnalytics
Purpose:
    - Evaluate order volume, average shipping lead time (days), and late
      shipment rates across customer countries and product categories.
    - Exclude rows with NULL order_date (19 records) from timeline metrics.
===============================================================================
*/

USE DataWarehouseAnalytics;
GO

SELECT
    c.country,
    p.category,
    COUNT(DISTINCT s.order_number) AS TotalOrders,
    SUM(s.quantity) AS TotalQuantity,
    CAST(AVG(DATEDIFF(DAY, s.order_date, s.shipping_date) * 1.0) AS DECIMAL(10, 2)) AS [Average days from order to shipment],
    COUNT(CASE WHEN s.shipping_date > s.due_date THEN 1 END) AS [Count of Late shipments],
    CAST(
        COUNT(CASE WHEN s.shipping_date > s.due_date THEN 1 END) * 100.0
        / NULLIF(COUNT(s.order_number), 0)
        AS DECIMAL(10, 2)
    ) AS [Percentage of late shipments]
FROM gold.fact_sales AS s
LEFT JOIN gold.dim_customers AS c
    ON s.customer_key = c.customer_key
LEFT JOIN gold.dim_products AS p
    ON s.product_key = p.product_key
WHERE s.order_date IS NOT NULL
GROUP BY
    c.country,
    p.category
ORDER BY
    c.country,
    p.category;
GO

/*
Key Findings:
- Across all valid orders, the company maintains a uniform 7.00-day shipping lead time
  across every country and product category, with 0 late shipments (100% on-time SLA).
- 19 rows in gold.fact_sales have NULL order_date and are excluded from timeline metrics.
*/
