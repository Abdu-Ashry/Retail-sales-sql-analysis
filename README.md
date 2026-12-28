# SQL Exploratory Data Analysis — Retail Sales

This project explores retail sales, customers, and products in **Microsoft SQL Server (T-SQL)**. It extends a guided course project ([DataWithBaraa/sql-data-analytics-project](https://github.com/DataWithBaraa/sql-data-analytics-project)) with data-quality checks, fixed reporting views, and independent analyses on profit margins, shipping SLA, and cohort retention.

## Business Questions
1. Are the tables clean enough for reporting (unique keys, valid grain, no orphan keys, valid dates)?
2. What is the overall scale of sales, orders, products, and customers?
3. Which categories, products, and customers drive revenue?
4. How do monthly sales and product performance change over time?
5. Which categories and subcategories generate the most gross profit vs. highest margin %?
6. Is the company meeting its promised shipping due dates?
7. Do customers acquired in different years come back for repeat purchases?

## Findings
- **Scale (`02`):** `$29,356,250` in total sales across `27,659` distinct orders (`60,423` units), `18,484` customers, and `295` products (`2010-12-29` to `2014-01-28`).
- **Revenue Mix (`05`):** Bikes account for **96.46%** (`$28,316,272`) of revenue. Accessories (`2.39%`) and Clothing (`1.16%`) make up the rest. Components have `0` sales.
- **Profitability (`07`):** 12 of 17 active subcategories have >60% gross margin (Socks is highest at `66.67%`, but only `$3,408` profit). Bikes have lower margins (`36.51%–43.75%`) but generate the most profit dollars (`Road Bikes`: `$5,300,363`; `Mountain Bikes`: `$4,354,332`).
- **Shipping SLA (`08`):** Every valid order ships in **7.00 days** with **0 late shipments** (100% on-time).
- **Cohort Retention (`09`):** Early cohorts (`2010–2012`) have `88.22%–92.86%` repeat-purchase rates. The `2013` cohort (`12,521` new customers) has a `15.45%` repeat rate because the dataset ends on `2014-01-28`.

## What I Got Wrong First
In my first version of the cohort retention query (`09`), I compared the `2013` repeat rate (`15.45%`) directly against `2010–2012` (`88%–93%`) and assumed retention collapsed in 2013. In reality, the dataset ends on `2014-01-28`, so `2013` customers had much less time to place a second order. Calling out that time-window bias is essential before presenting cohort numbers to stakeholders.

## Repository Structure
```text
sql-eda-portfolio-project/
├── README.md
├── .gitignore
├── data/
│   ├── gold.dim_customers.csv
│   ├── gold.dim_products.csv
│   ├── gold.fact_sales.csv
│   └── LICENSE
├── docs/
└── scripts/
    ├── 00_setup_database.sql
    ├── 01_data_quality_and_grain_validation.sql
    ├── 02_dimensions_dates_and_measures.sql
    ├── 03_magnitude_and_ranking_analysis.sql
    ├── 04_time_series_and_performance.sql
    ├── 05_part_to_whole_and_segmentation.sql
    ├── 06_reporting_views.sql
    ├── 07_profitability_analysis.sql
    ├── 08_shipping_sla_audit.sql
    └── 09_customer_cohort_retention.sql
```

## How to Run
1. Open **SQL Server Management Studio (SSMS)** and connect to your SQL Server instance.
2. Open `scripts/00_setup_database.sql`, update `@DataFolder` to your local `data\` folder path, and run it. It creates `DataWarehouseAnalytics` (if missing) and loads the three CSVs.
3. Run scripts `01` through `09` in order. Script `06` creates `gold.report_customers` and `gold.report_products`.

## Limitations
- `19` rows in `gold.fact_sales` have `order_date IS NULL` and are excluded from time-series, SLA, cohort, and view calculations.
- `2` products in `gold.dim_products` (`Components`) have `cost = 0` (neither has recorded sales).
- Age and recency in `06_reporting_views.sql` are anchored to `'2014-01-28'` (the latest `order_date` in the dataset).
- No primary or foreign keys are enforced in the database; integrity is checked in script `01`.

## Dataset Credit
Dataset and original guided project structure by **Data With Baraa** ([sql-data-analytics-project](https://github.com/DataWithBaraa/sql-data-analytics-project)), licensed under the MIT License (see `data/LICENSE`).
