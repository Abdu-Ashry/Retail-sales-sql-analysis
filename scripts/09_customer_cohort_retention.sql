/*
===============================================================================
Stage 7 (Task 7.3): Customer Cohort & Repeat-Purchase Retention
===============================================================================
Database: DataWarehouseAnalytics
Purpose:
    - Group customers by their first valid purchase year (cohort).
    - Compare one-time buyers (1 distinct order) vs. repeat buyers (2+ orders)
      and calculate each cohort's repeat-purchase rate.
===============================================================================
*/

USE DataWarehouseAnalytics;
GO

WITH ValidSales AS (
    SELECT
        customer_key,
        order_number,
        order_date,
        MIN(order_date) OVER (PARTITION BY customer_key) AS FirstPurchaseDate,
        MAX(order_date) OVER () AS SnapshotDate
    FROM gold.fact_sales
    WHERE order_date IS NOT NULL
),
CustomerOrders AS (
    SELECT
        customer_key,
        COUNT(DISTINCT order_number) AS TotalOrders,
        COUNT(DISTINCT CASE
            WHEN DATEDIFF(DAY, FirstPurchaseDate, order_date) <= 90 THEN order_number
        END) AS OrdersIn90Days,
        FirstPurchaseDate,
        CASE WHEN DATEDIFF(DAY, FirstPurchaseDate, SnapshotDate) >= 90 THEN 1 ELSE 0 END AS Has90Days
    FROM ValidSales
    GROUP BY
        customer_key,
        FirstPurchaseDate,
        SnapshotDate
),
CustomerCohorts AS (
    SELECT
        YEAR(FirstPurchaseDate) AS CohortYear,
        customer_key,
        TotalOrders,
        OrdersIn90Days,
        Has90Days,
        CASE
            WHEN TotalOrders = 1 THEN 'One-Time Buyer'
            WHEN TotalOrders >= 2 THEN 'Repeat Buyer'
        END AS CustomerType
    FROM CustomerOrders
)
SELECT
    CohortYear,
    COUNT(customer_key) AS TotalCustomers,
    SUM(CASE WHEN CustomerType = 'One-Time Buyer' THEN 1 ELSE 0 END) AS OneTimeBuyers,
    SUM(CASE WHEN CustomerType = 'Repeat Buyer' THEN 1 ELSE 0 END) AS RepeatBuyers,
    CAST(
        SUM(CASE WHEN CustomerType = 'Repeat Buyer' THEN 1 ELSE 0 END) * 100.0
        / NULLIF(COUNT(customer_key), 0)
        AS DECIMAL(10, 2)
    ) AS RepeatRatePct,
    SUM(Has90Days) AS EligibleCustomers90d,
    CAST(
        SUM(CASE WHEN Has90Days = 1 AND OrdersIn90Days >= 2 THEN 1 ELSE 0 END) * 100.0
        / NULLIF(SUM(Has90Days), 0)
        AS DECIMAL(10, 2)
    ) AS RepeatRate90dPct
FROM CustomerCohorts
GROUP BY
    CohortYear
ORDER BY
    CohortYear;
GO

/*
Key Findings:
- 90-day repeat rate (customers with a full 90 days of follow-up):
  2010: 0% (14), 2011: 0% (2,216), 2012: 1.46% (3,225), 2013: 8.27% (10,211).
- Lifetime repeat rates (88-93% for 2010-2012) reflect longer observation
  windows and should not be compared with newer cohorts.
*/
