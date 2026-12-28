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

WITH CustomerOrders AS (
    SELECT
        customer_key,
        COUNT(DISTINCT order_number) AS TotalOrders,
        MIN(order_date) AS FirstPurchaseDate
    FROM gold.fact_sales
    WHERE order_date IS NOT NULL
    GROUP BY
        customer_key
),
CustomerCohorts AS (
    SELECT
        YEAR(FirstPurchaseDate) AS CohortYear,
        customer_key,
        TotalOrders,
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
    ) AS RepeatRatePct
FROM CustomerCohorts
GROUP BY
    CohortYear
ORDER BY
    CohortYear;
GO

/*
Key Findings:
- Early acquisition cohorts (2010-2012) show strong repeat-purchase retention
  (88.22% to 92.86%), indicating high long-term loyalty among earlier buyers.
- 2013 saw a massive customer acquisition surge (12,521 new customers), but only
  15.45% placed a repeat order before the dataset ends on 2014-01-28.
- 2014 (partial year through Jan 28) shows 506 new customers with 1.38% repeat rate;
  converting the large 2013-2014 one-time buyer base is the top retention opportunity.
*/
