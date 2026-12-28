/*
  Creates DataWarehouseAnalytics, gold schema, and tables if they do not exist,
  then loads the three CSVs from data/. Does not drop an existing database.
*/

IF DB_ID('DataWarehouseAnalytics') IS NULL
    CREATE DATABASE DataWarehouseAnalytics;
GO

USE DataWarehouseAnalytics;
GO

IF SCHEMA_ID('gold') IS NULL
    EXEC('CREATE SCHEMA gold');
GO

IF OBJECT_ID('gold.dim_customers', 'U') IS NULL
CREATE TABLE gold.dim_customers (
    customer_key INT,
    customer_id INT,
    customer_number NVARCHAR(50),
    first_name NVARCHAR(50),
    last_name NVARCHAR(50),
    country NVARCHAR(50),
    marital_status NVARCHAR(50),
    gender NVARCHAR(50),
    birthdate DATE,
    create_date DATE
);
GO

IF OBJECT_ID('gold.dim_products', 'U') IS NULL
CREATE TABLE gold.dim_products (
    product_key INT,
    product_id INT,
    product_number NVARCHAR(50),
    product_name NVARCHAR(50),
    category_id NVARCHAR(50),
    category NVARCHAR(50),
    subcategory NVARCHAR(50),
    maintenance NVARCHAR(50),
    cost INT,
    product_line NVARCHAR(50),
    start_date DATE
);
GO

IF OBJECT_ID('gold.fact_sales', 'U') IS NULL
CREATE TABLE gold.fact_sales (
    order_number NVARCHAR(50),
    product_key INT,
    customer_key INT,
    order_date DATE,
    shipping_date DATE,
    due_date DATE,
    sales_amount INT,
    quantity TINYINT,
    price INT
);
GO

-- Update this folder path to match where you cloned the repo's data/ folder
DECLARE @DataFolder NVARCHAR(400) = N'C:\Users\abdua\OneDrive\Desktop\sql-ultimate-course-main\sql-eda-portfolio-project\data\';
DECLARE @Sql NVARCHAR(MAX);

TRUNCATE TABLE gold.dim_customers;
SET @Sql = N'BULK INSERT gold.dim_customers FROM ''' + @DataFolder + N'gold.dim_customers.csv'' WITH (FIRSTROW = 2, FIELDTERMINATOR = '','', TABLOCK);';
EXEC(@Sql);

TRUNCATE TABLE gold.dim_products;
SET @Sql = N'BULK INSERT gold.dim_products FROM ''' + @DataFolder + N'gold.dim_products.csv'' WITH (FIRSTROW = 2, FIELDTERMINATOR = '','', TABLOCK);';
EXEC(@Sql);

TRUNCATE TABLE gold.fact_sales;
SET @Sql = N'BULK INSERT gold.fact_sales FROM ''' + @DataFolder + N'gold.fact_sales.csv'' WITH (FIRSTROW = 2, FIELDTERMINATOR = '','', TABLOCK);';
EXEC(@Sql);
GO
