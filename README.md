# Nashville Housing Data Cleaning – SQL

## Project Overview

This project focuses on cleaning and preparing the Nashville Housing dataset using **MySQL**.

The objective was to improve data consistency, handle missing values, standardise formats, remove duplicate records, and restructure existing columns to make the dataset more suitable for further analysis.

## Tools & Technologies

- **Database:** MySQL 8.4
- **SQL Client:** DBeaver
- **Language:** SQL
- **Dataset:** Nashville Housing Data

## Data Cleaning Process

The following operations were performed:

### 1. Standardising Date Format

- Converted `SaleDate` from its original text representation (Month Day, Year) into a standard SQL `DATE` format.
- Used `STR_TO_DATE()` to parse the date values.
- Modified the column datatype using `ALTER TABLE`.

### 2. Populating Missing Property Addresses

- Identified records with missing or blank `PropertyAddress` values.
- Used a self-join on `ParcelID` to locate matching property records.
- Applied `TRIM()`, `NULLIF()`, and `COALESCE()` to handle blank values and retrieve available addresses.
- Updated missing addresses using the matching records.

### 3. Splitting Property Address

- Separated `PropertyAddress` into two new columns:
  - `PropertySplitAddress`
  - `PropertySplitCity`
- Used `SUBSTRING()` and `LOCATE()` to extract the address and city components.

### 4. Standardising Categorical Values

- Standardised the `SoldAsVacant` column.
- Replaced:
  - `Y` with `Yes`
  - `N` with `No`
- Used a `CASE WHEN` statement to perform the transformation.

### 5. Removing Duplicate Records

- Identified duplicate records using `ROW_NUMBER()` with `PARTITION BY`.
- Considered `ParcelID`, `PropertyAddress`, `SalePrice`, `SaleDate`, and `LegalReference` when identifying duplicates.
- Used a nested subquery to delete duplicate records while retaining the first occurrence.
- Adapted the deletion approach to MySQL, where the CTE-based deletion syntax used in SQL Server is not directly supported for this operation.

### 6. Removing Unused Columns

- Removed `PropertyAddress` after extracting its components into separate columns.
- Removed `TaxDistrict`, which was not required for the subsequent analysis.

## SQL Concepts Practised

- SELECT, UPDATE, DELETE
- ALTER TABLE and DROP COLUMN
- STR_TO_DATE()
- CASE WHEN
- COALESCE(), NULLIF(), TRIM()
- SUBSTRING(), LOCATE(), LENGTH()
- Self-JOIN
- Common Table Expressions (CTEs)
- Window Functions – ROW_NUMBER()
- Nested Subqueries
- GROUP BY and HAVING

## Key Learning Outcomes

- Handling missing and blank values in SQL.
- Working with date and string transformations.
- Using self-joins to populate missing information.
- Applying window functions to identify duplicate records.
- Performing data modifications and schema changes.
- Adapting SQL Server queries to MySQL syntax.

## Repository Structure

```text
SQL-Data-Cleaning-Nashville-Housing/
│__ nashville_housing_data
├── NashvilleHousingDataCleaning.sql
└── README.md
```

## Acknowledgement

Dataset and project inspiration: Alex The Analyst – Data Analyst Bootcamp.

This project was completed as part of my hands-on practice in SQL and data analytics.
