-- creating a data warehouse with three layers: bronze, silver, and gold
CREATE DATABASE DataWarehouse;
GO

-- making sure we are using the correct database
USE DataWarehouse;
GO

-- creating shemas for the three layers of the data warehouse
CREATE SCHEMA bronze;
GO

CREATE SCHEMA silver;
GO

CREATE SCHEMA gold;
GO

-- 1. table for account
CREATE TABLE bronze.account (
    account_number NVARCHAR(MAX),
    account_name NVARCHAR(MAX),
    account_type NVARCHAR(MAX),
    currency NVARCHAR(MAX)
);

-- 2. table for account mapping
CREATE TABLE bronze.account_mapping (
    AccountNumber NVARCHAR(MAX),
    AccountName NVARCHAR(MAX),
    PLLine NVARCHAR(MAX),
    StatementType NVARCHAR(MAX),
    SortOrder NVARCHAR(MAX),
    Notes NVARCHAR(MAX)
);

-- 3. table for store information
CREATE TABLE bronze.store (
    store_code NVARCHAR(MAX),
    country NVARCHAR(MAX),
    region NVARCHAR(MAX)
);

-- 4. table for store master data
CREATE TABLE bronze.storemaster (
    store_code NVARCHAR(MAX),
    store_name NVARCHAR(MAX),
    store_type NVARCHAR(MAX)
);

-- 5. table for gltransaction
CREATE TABLE bronze.gltransaction (
    transaction_id NVARCHAR(MAX),
    transaction_date NVARCHAR(MAX),
    store_code NVARCHAR(MAX),
    account_number NVARCHAR(MAX),
    amount_local NVARCHAR(MAX),
    currency NVARCHAR(MAX),
    document_number NVARCHAR(MAX),
    description NVARCHAR(MAX)
);
GO

USE DataWarehouse;
GO

-- 1. inserting data into account table
BULK INSERT bronze.account
FROM 'C:\Users\gomyx\Desktop\Construction d’un Data Warehouse\data\account.csv'
WITH (
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    FIRSTROW = 2,
    CODEPAGE = '65001'
);

-- 2. inserting data into account mapping table
BULK INSERT bronze.account_mapping
FROM 'C:\Users\gomyx\Desktop\Construction d’un Data Warehouse\data\account_mapping.csv'
WITH (
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    FIRSTROW = 2,
    CODEPAGE = '65001'
);

-- 3. inserting data into store table
BULK INSERT bronze.store
FROM 'C:\Users\gomyx\Desktop\Construction d’un Data Warehouse\data\store.csv'
WITH (
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    FIRSTROW = 2,
    CODEPAGE = '65001'
);

-- 4. inserting data into store master table
BULK INSERT bronze.storemaster
FROM 'C:\Users\gomyx\Desktop\Construction d’un Data Warehouse\data\store_master.csv'
WITH (
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    FIRSTROW = 2,
    CODEPAGE = '65001'
);

-- 5. inserting data into gltransaction table
BULK INSERT bronze.gltransaction
FROM 'C:\Users\gomyx\Desktop\Construction d’un Data Warehouse\data\transaction.csv'
WITH (
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    FIRSTROW = 2,
    CODEPAGE = '65001'
);
GO

USE DataWarehouse;
GO

-- 1. table for silver account
CREATE TABLE silver.account (
    account_number INT,
    account_name NVARCHAR(100),
    account_type NVARCHAR(100),
    currency NVARCHAR(10)
);

-- 2. table for silver account mapping
CREATE TABLE silver.account_mapping (
    account_number INT,
    account_name NVARCHAR(100),
    pl_line NVARCHAR(100),
    statement_type NVARCHAR(50),
    sort_order DECIMAL(10,2),
    notes NVARCHAR(MAX)
);

-- 3. table for silver store information
CREATE TABLE silver.store (
    store_code NVARCHAR(50),
    country NVARCHAR(50),
    region NVARCHAR(50)
);

-- 4. table for silver store master data
CREATE TABLE silver.storemaster (
    store_code NVARCHAR(50),
    store_name NVARCHAR(100),
    store_type NVARCHAR(50)
);

-- 5. table for silver gltransaction (important)
CREATE TABLE silver.gltransaction (
    transaction_id INT,
    transaction_date DATE,
    store_code NVARCHAR(50),
    account_number INT,
    amount_local DECIMAL(18,2),
    currency NVARCHAR(10),
    document_number NVARCHAR(100),
    description NVARCHAR(MAX)
);
GO

USE DataWarehouse;
GO

-- 1. Cleaning and inserting data into silver account table
INSERT INTO silver.account
SELECT 
    CAST(account_number AS INT),
    TRIM(account_name),
    TRIM(account_type),
    UPPER(TRIM(currency))
FROM bronze.account;

-- 2. cleaning and inserting data into silver account mapping table
INSERT INTO silver.account_mapping
SELECT 
    CAST(AccountNumber AS INT),
    TRIM(AccountName),
    REPLACE(TRIM(PLLine), 'P L', 'P&L'), -- fixing common typo in PLLine
    TRIM(StatementType),
    TRY_CAST(SortOrder AS DECIMAL(10,2)), -- we use TRY_CAST to handle any non-numeric values gracefully
    TRIM(Notes)
FROM bronze.account_mapping;

-- cleaning and inserting data into silver store information table
INSERT INTO silver.store
SELECT 
    UPPER(TRIM(store_code)),
    TRIM(country),
    TRIM(region)
FROM bronze.store;

-- 4. cleaning and inserting data into silver store master table
INSERT INTO silver.storemaster
SELECT 
    UPPER(TRIM(store_code)),
    TRIM(store_name),
    TRIM(store_type)
FROM bronze.storemaster;

-- 5. cleaning and inserting data into silver gltransaction table
INSERT INTO silver.gltransaction
SELECT 
    CAST(transaction_id AS INT),
    CAST(transaction_date AS DATE),
    UPPER(TRIM(store_code)),
    CAST(account_number AS INT),
    CAST(amount_local AS DECIMAL(18,2)),
    UPPER(TRIM(currency)),
    TRIM(document_number),
    TRIM(description)
FROM bronze.gltransaction;
GO

USE DataWarehouse;
GO

-- 1. checking the number of records in each table to ensure that data has been loaded correctly
SELECT 
    'GL Transaction' AS TableName,
    (SELECT COUNT(*) FROM bronze.gltransaction) AS BronzeCount,
    (SELECT COUNT(*) FROM silver.gltransaction) AS SilverCount;

-- 2. searching for duplicate transaction IDs in the silver gltransaction table
-- if result is blank or zero, it means there are no duplicates and data quality is good
SELECT transaction_id, COUNT(*) as DuplicateCount
FROM silver.gltransaction
GROUP BY transaction_id
HAVING COUNT(*) > 1;

-- 3. confirming that all store codes in the silver gltransaction table are present in the silver store table
-- the result should be zero, indicating that all store codes in gltransaction have a corresponding entry in the store table
SELECT COUNT(*) AS MissingStoreCodes
FROM silver.gltransaction
WHERE store_code IS NULL OR TRIM(store_code) = '';
GO


USE DataWarehouse;
GO

-- 1. creating the dimension table for stores (Dim Store)
-- we join the store information with the store master data to get a complete view of each store, including its name and type, which will be useful for analysis in the fact table
CREATE VIEW gold.dimstore AS
SELECT 
    s.store_code,
    sm.store_name,
    s.country,
    s.region,
    sm.store_type
FROM silver.store s
LEFT JOIN silver.storemaster sm ON s.store_code = sm.store_code;
GO

-- 2. creating the dimension table for accounts (Dim Account)
-- we join the account information with the account mapping to enrich our account dimension with additional attributes like PL line and statement type, which will help in categorizing accounts in our fact table
CREATE VIEW gold.dimaccount AS
SELECT 
    a.account_number,
    a.account_name,
    a.account_type,
    am.pl_line,
    am.statement_type,
    a.currency
FROM silver.account a
LEFT JOIN silver.account_mapping am ON a.account_number = am.account_number;
GO

-- 3. craeteing the fact table for general ledger transactions (Fact GL)
-- here we select the relevant fields from the silver gltransaction table to create our fact table, which will be used for analysis and reporting. We ensure that the data types are consistent and that we have all necessary attributes for our analysis.
CREATE VIEW gold.fact_gl AS
SELECT 
    transaction_id,
    transaction_date,
    store_code,
    account_number,
    amount_local,
    currency,
    document_number,
    description
FROM silver.gltransaction;
GO

USE DataWarehouse;
GO

-- joining the fact table with the dimension tables to create a comprehensive view of the transactions, including store and account details. This will allow us to perform more detailed analysis on the transactions, such as analyzing by store location or account type.
SELECT TOP 100
    f.transaction_date,
    f.document_number,
    s.store_name,
    s.country,
    s.region,
    a.account_name,
    a.pl_line,
    f.amount_local,
    f.currency,
    f.description
FROM gold.fact_gl f
INNER JOIN gold.dimstore s ON f.store_code = s.store_code
INNER JOIN gold.dimaccount a ON f.account_number = a.account_number
ORDER BY f.transaction_date DESC;
GO



-- garanting that each account number appears only once in the dimaccount view by using GROUP BY and aggregate functions to handle any duplicates in the account mapping. This ensures that our dimension table is clean and ready for use in analysis without any issues related to duplicate entries.
ALTER VIEW gold.dimaccount AS
SELECT 
    a.account_number,
    MAX(a.account_name) AS account_name, -- we use MAX here to select one of the duplicate account names, assuming they are the same or we want to keep one of them. In a real scenario, we would need to investigate the duplicates to determine the best way to handle them.
    MAX(a.account_type) AS account_type,
    MAX(am.pl_line) AS pl_line,
    MAX(am.statement_type) AS statement_type,
    MAX(a.currency) AS currency
FROM silver.account a
LEFT JOIN silver.account_mapping am ON a.account_number = am.account_number
GROUP BY a.account_number; --this ensures that we get one record per account number in the dimension table, which is essential for maintaining the integrity of our data warehouse and ensuring accurate analysis when joining with the fact table.