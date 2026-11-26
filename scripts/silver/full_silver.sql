/*
===============================================================================
                            CREATE SILVER LAYER TABLES
===============================================================================
Script Purpose:
    This script creates the Silver Layer tables in the data warehouse.
    It checks if each table exists and drops it before recreating it to
    ensure a clean structure for data loading and transformation.

    The script creates six tables containing CRM and ERP data, covering
    customer information, product details, sales transactions, customer
    locations, customer demographics, and product categories.

    Each table includes a dwh_create_date column to track record creation
    timestamps.

Purpose:
    To establish the Silver Layer as the foundation for data cleansing,
    standardization, and transformation before loading data into the
    Gold Layer for reporting and analytics.
===============================================================================
*/

--Create tables for the silver layer
-- First code is to check if the table exists, delete it, and create a new one
IF OBJECT_ID ('silver.crm_cust_info', 'U') IS NOT NULL
DROP TABLE silver.crm_cust_info;
CREATE TABLE silver.crm_cust_info (
cst_id INT,
cst_key NVARCHAR (50),
cst_firstname NVARCHAR (50),
cst_lastname NVARCHAR (50),
cst_marital_status NVARCHAR (50),
cst_gndr  VARCHAR(50),
cst_create_date DATE,
dwh_create_date DATETIME2 DEFAULT GETDATE()

);

IF OBJECT_ID ('silver.crm_prd_info', 'U') IS NOT NULL
DROP TABLE silver.crm_prd_info;
CREATE TABLE silver.crm_prd_info (
prd_id INT,
cat_id NVARCHAR (50),
prd_key NVARCHAR (50),
prd_nm NVARCHAR (50),
prd_cost INT,
prd_line NVARCHAR (50),
prd_start_dt DATE,
prd_end_dt DATE,
dwh_create_date DATETIME2 DEFAULT GETDATE()
);

IF OBJECT_ID ('silver.crm_sales_details', 'U') IS NOT NULL
DROP TABLE silver.crm_sales_details;
CREATE TABLE silver.crm_sales_details (
sls_ord_num  NVARCHAR (50),
sls_ord_key  NVARCHAR (50),
sls_cust_id  INT,
sls_order_dt DATE,
sls_ship_dt  DATE,
sls_due_dt   DATE,
sls_sales    INT,
sls_quantity INT,
sls_price    INT,
dwh_create_date DATETIME2 DEFAULT GETDATE()
);

IF OBJECT_ID ('silver.erp_loc_a101', 'U') IS NOT NULL
DROP TABLE silver.erp_loc_a101;
CREATE TABLE silver.erp_loc_a101 (
cid    NVARCHAR (50),
cntry  NVARCHAR (50),
dwh_create_date DATETIME2 DEFAULT GETDATE()
);
GO

IF OBJECT_ID ('silver.erp_cust_az12', 'U') IS NOT NULL
DROP TABLE silver.erp_cust_az12;
CREATE TABLE silver.erp_cust_az12 (
cid    NVARCHAR (50),
bdate  DATE,
gen    NVARCHAR (50),
dwh_create_date DATETIME2 DEFAULT GETDATE()
);
GO

IF OBJECT_ID ('silver.erp_px_cat_g1v2', 'U') IS NOT NULL
DROP TABLE silver.erp_px_cat_g1v2;
CREATE TABLE silver.erp_px_cat_g1v2 (
id          NVARCHAR (50),
cat         NVARCHAR (50),
subcat      NVARCHAR (50),
maintenance NVARCHAR (50),
dwh_create_date DATETIME2 DEFAULT GETDATE()
); 

/*
===============================================================================
Stored Procedure: Load Silver Layer
===============================================================================
Script Purpose:
    This stored procedure loads data into the Silver Layer of the data
    warehouse by extracting data from the Bronze Layer, transforming it,
    and inserting the cleaned data into the corresponding Silver tables.

    It performs the following operations:
    - Truncates existing data in the Silver tables before loading.
    - Removes duplicate customer records using ROW_NUMBER().
    - Cleans and standardizes customer names, marital status, and gender.
    - Transforms product keys and standardizes product categories.
    - Handles invalid dates and corrects sales and pricing inconsistencies.
    - Standardizes customer demographics and country information.
    - Loads CRM and ERP data into their respective Silver tables.
    - Tracks the loading duration of each table.

Execution:
    EXEC silver.load_silver;

===============================================================================
*/

CREATE OR ALTER PROCEDURE silver.load_silver AS
BEGIN
DECLARE @start_time DATETIME, @end_time DATETIME
	BEGIN TRY
		PRINT '===================================================';
		PRINT 'LOADIND SILVER LAYER'
		PRINT '===================================================';

		PRINT '---------------------------------------------------';
		PRINT 'LOADING CRM TABLES';
		PRINT '---------------------------------------------------';

		-- Loading silver.crm_cust_info 
		SET @start_time = GETDATE();
		PRINT '---------------------------------------------------';
		PRINT '>> Truncating Table: silver.crm_cust_info';
		TRUNCATE TABLE silver.crm_cust_info;
		PRINT '>> Inserting Table: silver.crm_cust_info';
		INSERT INTO silver.crm_cust_info (
		cst_id,
		cst_key,
		cst_firstname,
		cst_lastname,
		cst_marital_status,
		cst_gndr,
		cst_create_date)

		SELECT 
		cst_id,
		cst_key,
		TRIM (cst_firstname) AS cst_firstname,
		TRIM (cst_lastname) AS cst_lastname,
		CASE WHEN UPPER(TRIM(cst_marital_status)) = 'S' THEN 'Single'
			 WHEN UPPER(TRIM(cst_marital_status)) = 'M' THEN 'Married'
			 ELSE 'n/a'
			 END cst_marital_status,
		CASE WHEN UPPER(TRIM(cst_gndr)) = 'F' THEN 'Female'
			WHEN UPPER(TRIM(cst_gndr)) = 'M' THEN 'Male'
			ELSE 'n/a'
		END cst_gndr,
		cst_create_date
		FROM (
		SELECT *,
		ROW_NUMBER() OVER (PARTITION BY cst_id ORDER BY cst_create_date DESC) AS flag_last 
		FROM bronze.crm_cust_info) t
		WHERE flag_last = 1 
		SET @end_time = GETDATE ();
		PRINT '>> Load Duration: ' + CAST(DATEDIFF (second, @start_time, @end_time) AS NVARCHAR) + 'seconds';
		PRINT '-----------';

		-- Loading silver.crm_prd_info 
		SET @start_time = GETDATE();
		PRINT '---------------------------------------------------';
		PRINT '>> Truncating Table: silver.crm_prd_info';
		TRUNCATE TABLE silver.crm_prd_info
		PRINT '>> Inserting Table: silver.crm_prd_info';
		INSERT INTO silver.crm_prd_info (
		prd_id,
		cat_id,
		prd_key,
		prd_nm,
		prd_cost,
		prd_line,
		prd_start_dt ,
		prd_end_dt
		)
		SELECT 
		prd_id,
		REPLACE(SUBSTRING(prd_key,1,5),'-', '_') AS cat_id,
		SUBSTRING(prd_key, 7, LEN(prd_key)) AS prd_key,
		prd_nm,
		ISNULL(prd_cost, 0) AS prd_cost,
		CASE WHEN UPPER(TRIM(prd_line)) = 'M' THEN 'Mountain'
			 WHEN UPPER(TRIM(prd_line)) = 'R' THEN 'Road'
			 WHEN UPPER(TRIM(prd_line)) = 'S' THEN 'Other Sales'
			 WHEN UPPER(TRIM(prd_line)) = 'T' THEN 'Touring'
			 ELSE 'n/a'
		END AS prd_line,
		CAST(prd_start_dt AS DATE) AS prd_start_dt,
		CAST(lEAD(prd_start_dt) OVER (PARTITION BY prd_key ORDER BY prd_start_dt)-1 AS DATE) AS prd_end_dt
		FROM bronze.crm_prd_info
		SET @end_time = GETDATE ();
		PRINT '>> Load Duration:' + CAST(DATEDIFF (second, @start_time, @end_time) AS NVARCHAR) + 'seconds';
		PRINT '-----------';

		-- Loading silver.crm_sales_details  
		SET @start_time = GETDATE();
		PRINT '---------------------------------------------------';
		PRINT '>> Truncating Table: silver.crm_sales_details';
		TRUNCATE TABLE silver.crm_sales_details;
		PRINT '>> Inserting Table: silver.crm_sales_details';
		INSERT INTO silver.crm_sales_details (
		sls_ord_num ,
		sls_ord_key ,
		sls_cust_id ,
		sls_order_dt,
		sls_ship_dt,
		sls_due_dt,
		sls_sales,
		sls_quantity,
		sls_price
		)
		SELECT 
		sls_ord_num,
		sls_ord_key,
		sls_cust_id,
		CASE WHEN sls_order_dt = 0 OR LEN(sls_order_dt) != 8 THEN NULL
			ELSE CAST(CAST(sls_order_dt AS VARCHAR) AS DATE)
			END AS sls_order_dt,
		CASE WHEN sls_ship_dt = 0 OR LEN(sls_ship_dt) != 8 THEN NULL
			ELSE CAST(CAST(sls_ship_dt AS VARCHAR) AS DATE)
			END AS sls_ship_dt,
		CASE WHEN sls_due_dt = 0 OR LEN(sls_due_dt) != 8 THEN NULL
			ELSE CAST(CAST(sls_due_dt AS VARCHAR) AS DATE)
			END AS sls_due_dt,
		CASE WHEN sls_sales IS NULL OR sls_sales <= 0 OR sls_sales != sls_quantity * ABS(sls_price)
			 THEN sls_quantity * ABS(sls_price)
			 ELSE sls_sales
			 END AS sls_sales,	
		 sls_quantity,
		CASE WHEN sls_price IS NULL OR sls_price <= 0 
			 THEN sls_sales / sls_quantity
			 ELSE sls_price
		END AS sls_price
		FROM bronze.crm_sales_details
		SET @end_time = GETDATE ();
		PRINT '>> Load Duration:' + CAST(DATEDIFF (second, @start_time, @end_time) AS NVARCHAR) + 'seconds';
		PRINT '-----------';

		PRINT '---------------------------------------------------';
		PRINT 'LOADING ERP TABLES';
		PRINT '---------------------------------------------------';

		-- Loading silver.erp_cust_az12 
		SET @start_time = GETDATE();
		PRINT '---------------------------------------------------';
		PRINT '>> Truncating Table: silver.erp_cust_az12';
		TRUNCATE TABLE silver.erp_cust_az12;
		PRINT '>> Inserting Table: silver.erp_cust_az12';
		INSERT INTO silver.erp_cust_az12 (
		cid,
		bdate,
		gen
		)
		SELECT 
		CASE WHEN cid LIKE 'NAS%'
			 THEN SUBSTRING(cid,4,LEN(cid)) 
			 ELSE cid
			 END cid,
		CASE WHEN bdate > GETDATE()
			 THEN NULL
			 ELSE bdate
		END bdate,
		CASE WHEN UPPER(TRIM(gen)) IN ('F', 'FEMALE') THEN 'Female' 
			 WHEN UPPER(TRIM(gen)) IN ('M', 'MALE') THEN 'Male' 
			 ELSE 'n/a'
		END gen
		FROM bronze.erp_cust_az12
		SET @end_time = GETDATE ();
		PRINT '>> Load Duration:' + CAST(DATEDIFF (second, @start_time, @end_time) AS NVARCHAR) + 'seconds';
		PRINT '-----------';

		-- Loading silver.erp_loc_a101 
		SET @start_time = GETDATE();
		PRINT '---------------------------------------------------';
		PRINT '>> Truncating Table: silver.erp_loc_a101';
		TRUNCATE TABLE silver.erp_loc_a101;
		PRINT '>> Inserting Table: silver.erp_loc_a101';
		INSERT INTO silver.erp_loc_a101 (
		cid,
		cntry
		)
		SELECT 
		REPLACE (cid, '-', '') cid,
		CASE WHEN TRIM(cntry) = 'DE' THEN 'Germany'
			 WHEN TRIM(cntry) IN ('USA','US') THEN 'United States'
			 WHEN TRIM(cntry) = '' OR cntry IS  NULL THEN 'n/a'
			 ELSE TRIM(cntry)
		END  cntry
		FROM bronze.erp_loc_a101
		SET @end_time = GETDATE ();
		PRINT '>> Load Duration:' + CAST(DATEDIFF (second, @start_time, @end_time) AS NVARCHAR) + 'seconds';
		PRINT '-----------';

		-- Loading silver.erp_px_cat_g1v2'; 
		SET @start_time = GETDATE();
		PRINT '---------------------------------------------------';
		PRINT '>> Truncating Table: silver.erp_px_cat_g1v2';
		TRUNCATE TABLE silver.erp_px_cat_g1v2
		PRINT '>> Inserting Table: silver.erp_px_cat_g1v2';
		INSERT INTO silver.erp_px_cat_g1v2 (
		id,
		cat,
		subcat,
		maintenance
		)
		SELECT 
		id,
		cat,
		subcat,
		maintenance
		FROM bronze.erp_px_cat_g1v2
		SET @end_time = GETDATE ();
		PRINT '>> Load Duration:' + CAST(DATEDIFF (second, @start_time, @end_time) AS NVARCHAR) + 'seconds';
		PRINT '-----------';
	END TRY
	BEGIN CATCH
	END CATCH
END

EXEC silver.load_silver
 
 

