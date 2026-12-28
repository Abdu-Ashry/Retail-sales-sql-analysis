# SQL Exploratory Data Analysis — Retail Sales & Customer Analytics

![SQL Server](https://img.shields.io/badge/Database-Microsoft%20SQL%20Server-CC2927?style=flat-square&logo=microsoftsqlserver)
![T-SQL](https://img.shields.io/badge/Language-T--SQL-0078D4?style=flat-square)
![Status](https://img.shields.io/badge/Status-Completed-2EA44F?style=flat-square)

An end-to-end **Exploratory Data Analysis (EDA)** and business reporting project built exclusively in **Microsoft SQL Server (T-SQL)** on the `DataWarehouseAnalytics` star-schema database.

---

## Table of Contents
1. [Project Overview](#project-overview)
2. [Objectives](#objectives)
3. [Dataset Description](#dataset-description)
4. [Tools & Technologies](#tools--technologies)
5. [SQL Skills Demonstrated](#sql-skills-demonstrated)
6. [Project Workflow](#project-workflow)
7. [Key Analyses & Findings](#key-analyses--findings)
8. [Repository Structure](#repository-structure)
9. [How to Run the Project](#how-to-run-the-project)
10. [Limitations & Assumptions](#limitations--assumptions)
11. [Conclusion](#conclusion)

---

## Project Overview
Retail leadership needs a reliable, data-driven view of historical sales performance, customer purchasing behavior, product profitability, and fulfillment reliability. Because `DataWarehouseAnalytics` has **no enforced primary or foreign keys** and every column is nullable, jumping straight into KPI reporting risks silent double-counting, broken joins, or distorted averages.

This project follows a structured analytical workflow:
1. Validate table grain, key uniqueness, referential integrity, and data quality first.
2. Explore dimensions, date boundaries, core business measures, magnitude, and rankings.
3. Analyze time-series trends, cumulative growth, product performance, and customer/product segments.
4. Deploy reusable, bug-free SQL reporting views (`gold.report_customers` and `gold.report_products`).
5. Answer independent business questions on **gross profit margins**, **shipping SLA compliance**, and **cohort retention**.

---

## Objectives
- Verify data integrity (uniqueness, `NULL`s, orphan keys, and line-item arithmetic) before reporting.
- Profile customer demographics, product catalog attributes, and historical date coverage (`2010-12-29` to `2014-01-28`).
- Measure revenue, volume, and profitability across categories, subcategories, and countries.
- Build reusable SQL views anchored to the dataset snapshot date (`2014-01-28`) with exact decimal precision.
- Uncover actionable retention and margin insights for business stakeholders.

---

## Dataset Description
- **Database Name:** `DataWarehouseAnalytics` (Schema: `gold`)
- **Enforced Constraints:** `0` Primary Keys, `0` Foreign Keys (validated via SQL in `01_data_quality_and_grain_validation.sql`)

| Table | Purpose | Verified Row Count |
|---|---|---:|
| `gold.dim_customers` | Customer demographics (`customer_key`, `country`, `marital_status`, `gender`, `birthdate`, `create_date`) | 18,484 |
| `gold.dim_products` | Product catalog (`product_key`, `category`, `subcategory`, `cost`, `product_line`, `maintenance`) | 295 |
| `gold.fact_sales` | Transaction-line sales facts (`order_number`, `product_key`, `customer_key`, `order_date`, `shipping_date`, `due_date`, `sales_amount`, `quantity`, `price`) | 60,398 |

**Logical Relationships (Star Schema):**
- `gold.fact_sales.customer_key` → `gold.dim_customers.customer_key`
- `gold.fact_sales.product_key` → `gold.dim_products.product_key`

---

## Tools & Technologies
- **Microsoft SQL Server**
- **T-SQL (Transact-SQL)**
- **SQL Server Management Studio (SSMS)**

---

## SQL Skills Demonstrated
- **Data Quality & Validation:** Key uniqueness checks, `GROUP BY ... HAVING COUNT(*) > 1` grain verification, `LEFT JOIN ... IS NULL` orphan-key detection, `NULL` auditing, and line-item arithmetic validation.
- **Joins & Set Operations:** `LEFT JOIN` star-schema queries and `UNION ALL` KPI summary tables.
- **Common Table Expressions (CTEs):** Multi-stage analytical pipelines for cohorting, segmentation, and reporting views.
- **Window Functions:** `SUM() OVER`, `AVG() OVER`, `LAG()`, `RANK()` for running totals, moving averages, year-over-year comparisons, and rankings.
- **Conditional Logic & `NULL` Handling:** `CASE` segmentation, `ISNULL`, `COALESCE`, `NULLIF` (divide-by-zero protection), and `TRIM(CONCAT(...))`.
- **Date & Numeric Functions:** `DATETRUNC`, `DATEDIFF`, `YEAR`, `MONTH`, `DAY`, `CAST(... AS DECIMAL(10, 2))` to prevent T-SQL integer truncation.
- **Reusable Views:** `DROP VIEW IF EXISTS` + `CREATE VIEW` for `gold.report_customers` and `gold.report_products`.

---

## Project Workflow
1. **Stage 1 — Data Quality & Grain Validation:** Verified zero duplicate keys, zero orphan keys, exact `sales_amount = quantity * price` consistency, `19` `fact_sales` rows with `NULL` `order_date`, and `2` `dim_products` rows with `cost = 0`.
2. **Stage 2 — Dimensions, Date Range & Core Measures:** Profiled all dimension values, established the `37`-month order span (`2010-12-29` to `2014-01-28`), and computed core KPIs.
3. **Stage 3 — Magnitude & Ranking Analysis:** Ranked top/bottom products and top/fewest-order customers across countries and categories.
4. **Stage 4 — Time-Series & Performance Analysis:** Tracked monthly revenue trends, cumulative sales, and yearly product performance vs. average and prior year.
5. **Stage 5 — Part-to-Whole & Segmentation:** Measured category revenue share, product cost tiers, and `VIP` / `Regular` / `New` customer segments.
6. **Stage 6 — Reporting Views:** Deployed `gold.report_customers` and `gold.report_products`.
7. **Stage 7 — Independent Business Analysis:** Investigated gross profit margins, shipping SLA compliance, and customer cohort retention.

---

## Key Analyses & Findings

### 1. Core Business Scale (`02_dimensions_dates_and_measures.sql`)
- **Total Sales:** `$29,356,250` across **27,659** distinct orders (**60,423** units sold).
- **Average Selling Price:** `$486.04`
- **Customer & Catalog Coverage:** **18,484** customers (all active) and **295** products.

### 2. Category Revenue Concentration (`05_part_to_whole_and_segmentation.sql`)
- **Bikes** generate **96.46%** (`$28,316,272`) of total revenue, followed by **Accessories** (`2.39%`, `$700,262`) and **Clothing** (`1.16%`, `$339,716`).
- **Components** and `NULL`-category items recorded `0` sales.

### 3. Gross Profit & Margin Analysis (`07_profitability_analysis.sql`)
- **12 of 17** active subcategories achieve **>60% gross margin** (led by `Socks` at **66.67%**, though only `$3,408` in gross profit).
- **Bikes** operate at lower margins (**36.51%–43.75%**) but generate the overwhelming majority of actual profit dollars (`Road Bikes`: **`$5,300,363`**, `Mountain Bikes`: **`$4,354,332`**, `Touring Bikes`: **`$1,454,870`**).
- **Jerseys** (`23.11%`) and **Caps** (`22.22%`) are low-margin outliers within Clothing.

### 4. Shipping SLA Audit (`08_shipping_sla_audit.sql`)
- Across all valid orders (`order_date IS NOT NULL`), the company maintains a uniform **7.00-day** shipping lead time across every country and category with **0 late shipments (100% on-time SLA)**.

### 5. Customer Cohort & Repeat-Purchase Retention (`09_customer_cohort_retention.sql`)
- Early cohorts (**2010–2012**) achieved **88.22%–92.86%** repeat-purchase rates.
- **2013** saw a major acquisition surge (**12,521** new customers), but only **15.45%** placed a repeat order before the dataset ends on `2014-01-28`, making the 2013–2014 one-time buyer base the primary retention opportunity.

---

## Repository Structure

```text
sql-eda-portfolio-project/
├── README.md
├── .gitignore
├── docs/
└── scripts/
    ├── 01_data_quality_and_grain_validation.sql
    ├── 01_data_quality_and_grain_validation_formatted.sql
    ├── 02_dimensions_dates_and_measures.sql
    ├── 03_magnitude_and_ranking_analysis.sql
    ├── 04_time_series_and_performance.sql
    ├── 05_part_to_whole_and_segmentation.sql
    ├── 06_reporting_views.sql
    ├── 07_profitability_analysis.sql
    ├── 08_shipping_sla_audit.sql
    └── 09_customer_cohort_retention.sql
```

---

## How to Run the Project
> **Prerequisite:** This repository contains T-SQL scripts only; the `DataWarehouseAnalytics` database backup/CSV files are **not** included in this repository.

1. Install **Microsoft SQL Server** and **SQL Server Management Studio (SSMS)**.
2. Restore or load the `DataWarehouseAnalytics` database (`gold.dim_customers`, `gold.dim_products`, `gold.fact_sales`).
3. Open SSMS, connect to your SQL Server instance, and execute the scripts in `scripts/` in numerical order (`01` through `09`).
4. Script `06_reporting_views.sql` creates `gold.report_customers` and `gold.report_products` in `DataWarehouseAnalytics`.

---

## Limitations & Assumptions
- **Missing `order_date`:** `19` rows in `gold.fact_sales` have `order_date IS NULL` and are excluded from time-series, SLA, cohort, and view calculations.
- **Zero-Cost Products:** `2` products in `gold.dim_products` (`Components`) have `cost = 0` (neither has recorded sales).
- **Snapshot Date:** Customer age and recency in `gold.report_customers` and `gold.report_products` are anchored to `'2014-01-28'` (the latest valid `order_date` in the dataset) rather than `GETDATE()`.
- **No Enforced Constraints:** Referential integrity and key uniqueness are verified via SQL rather than database-level PK/FK constraints.

---

## Conclusion
This project demonstrates end-to-end **SQL Server / T-SQL** proficiency—from schema discovery and data-quality auditing to star-schema analytics, reusable view engineering, and business-focused profitability, SLA, and cohort reporting.
