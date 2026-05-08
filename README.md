````markdown
# 🏗️ Data Warehouse Project — Bronze → Silver → Gold

## 📌 Overview

This project demonstrates the creation of a complete **Data Warehouse** using SQL Server and Power BI.

The goal is to transform raw financial CSV files into clean and structured analytical data using a modern layered architecture.

```text
CSV Files → Bronze → Silver → Gold → Power BI
```

---

# 🎯 Objectives

- Import raw CSV files into SQL Server
- Build a layered Data Warehouse architecture
- Clean and standardize data
- Create a Star Schema model
- Prepare data for analytics and reporting
- Build dashboards in Power BI

---

# 🏛️ Architecture

## 🥉 Bronze Layer — Raw Data

Stores raw CSV data without modifications.

### Tables
- `bronze.account`
- `bronze.account_mapping`
- `bronze.store`
- `bronze.storemaster`
- `bronze.gltransaction`

### Features
- Raw ingestion
- No transformations
- Source preservation

---

## 🥈 Silver Layer — Cleaned Data

Cleans and standardizes the raw data.

### Transformations
- Remove extra spaces using `TRIM()`
- Standardize text using `UPPER()`
- Convert data types using `CAST()`
- Fix inconsistent values
- Handle NULL values
- Prepare data for analysis

### Example

```sql
UPPER(TRIM(currency))
```

---

## 🥇 Gold Layer — Analytical Model

Creates a Star Schema optimized for reporting and analytics.

### Dimensions
- `gold.dimstore`
- `gold.dimaccount`

### Fact Table
- `gold.fact_gl`

### Relationships
- Transactions ↔ Stores
- Transactions ↔ Accounts

---

# 📂 Project Structure

```text
DataWarehouse/
│
├── SQL/
│   ├── create_database.sql
│   ├── bronze_layer.sql
│   ├── silver_layer.sql
│   ├── gold_layer.sql
│   └── data_quality_checks.sql
│
├── data/
│   ├── account.csv
│   ├── account_mapping.csv
│   ├── store.csv
│   ├── store_master.csv
│   └── transaction.csv
│
├── PowerBI/
│   └── dashboard.pbix
│
└── README.md
```

---

# ⚙️ Technologies Used

| Technology | Purpose |
|---|---|
| SQL Server | Data Warehouse |
| SSMS | SQL Development |
| T-SQL | ETL & Transformations |
| Power BI | Reporting & Visualization |

---

# 📥 Data Ingestion

CSV files were imported using `BULK INSERT`.

### Example

```sql
BULK INSERT bronze.account
FROM 'path/account.csv'
WITH (
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    FIRSTROW = 2,
    CODEPAGE = '65001'
);
```

---

# 🧹 Data Cleaning

Main cleaning operations:

- Remove spaces
- Standardize text
- Convert data types
- Fix inconsistent values
- Validate records

### Example

```sql
REPLACE(TRIM(PLLine), 'P L', 'P&L')
```

---

# 🧪 Data Quality Checks

Checks implemented:

- Duplicate detection
- NULL validation
- Record count verification
- Relationship consistency

### Example

```sql
SELECT transaction_id, COUNT(*)
FROM silver.gltransaction
GROUP BY transaction_id
HAVING COUNT(*) > 1;
```

---

# 📊 Power BI Dashboards

The Gold layer was connected directly to Power BI.

### Dashboards
- Financial Performance (P&L)
- Revenue Analysis
- Store Performance
- Trend Analysis
- Regional Analysis

---

# 🚀 Skills Developed

- Data Warehousing
- ETL Pipelines
- SQL & T-SQL
- Data Cleaning
- Star Schema Modeling
- Power BI
- Data Quality Management

---

# ✅ Conclusion

This project successfully implemented a complete Data Warehouse pipeline using the Bronze → Silver → Gold architecture.

The final solution transforms raw financial data into reliable analytical datasets ready for reporting and business intelligence.

---

# 👨‍💻 Author

**Mohamed Marra**

````
"# Syst-me-Int-gr-de-Performance-Financi-re-et-Op-rationnelle" 
