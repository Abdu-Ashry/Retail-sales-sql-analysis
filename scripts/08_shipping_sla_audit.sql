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
    COUNT(DISTINCT CASE WHEN s.shipping_date > s.due_date THEN s.order_number END) AS [Count of Late orders],
    CAST(
        COUNT(DISTINCT CASE WHEN s.shipping_date > s.due_date THEN s.order_number END) * 100.0
        / NULLIF(COUNT(DISTINCT s.order_number), 0)
        AS DECIMAL(10, 2)
    ) AS [Percentage of late orders]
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
  across every country and product category, with 0 late orders.
- Every line ships exactly 7 days after ordering and 5 days before its due date.
  This lack of variation suggests rule-generated dates, so it is not evidence
  of real fulfillment performance.
- 19 rows in gold.fact_sales have NULL order_date and are excluded from timeline metrics.
*/
