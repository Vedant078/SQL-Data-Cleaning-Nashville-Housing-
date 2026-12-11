-- Cleaning Data in SQL Queries

-- STANDARDISING DATE FORMAT
-- CHANGING FROM Month day,year format to standard Date format without DATETIME
SELECT
    SaleDate
FROM housing_raw;

UPDATE housing_raw
SET SaleDate = STR_TO_DATE(SaleDate, '%M %e, %Y');

ALTER TABLE housing_raw
MODIFY column SaleDate Date; 

DESCRIBE housing_raw; -- SaleDate datatype changed to date.

-- ---------------------------------------------------------------------------------------------- --

-- POPULATE Property address DATA

SELECT
    a.ParcelID,
    a.PropertyAddress,
    b.ParcelID,
    b.PropertyAddress,
    COALESCE(
        NULLIF(TRIM(a.PropertyAddress), ''),
        NULLIF(TRIM(b.PropertyAddress), '')
    ) AS UpdatedAddress
FROM housing_raw a
JOIN housing_raw b
    ON a.ParcelID = b.ParcelID
    AND a.UniqueID <> b.UniqueID
WHERE NULLIF(TRIM(a.PropertyAddress), '') IS NULL;


-- updating the table. 
UPDATE housing_raw a
JOIN housing_raw b
    ON a.ParcelID = b.ParcelID
    AND a.UniqueID <> b.UniqueID
SET a.PropertyAddress = b.PropertyAddress
WHERE NULLIF(TRIM(a.PropertyAddress), '') IS NULL
AND NULLIF(TRIM(b.PropertyAddress), '') IS NOT NULL;

-- verifying 
select count(*) from housing_raw
WHERE NULLIF(TRIM(PropertyAddress), '') IS NULL; -- Results in 0 as count....ALTER

-- ---------------------------------------------------------- -- 
-- BREAKING ADDRESS IN PARTS - Address, City, State

SELECT PropertyAddress from housing_raw;

-- using substring for partitioning address into - address + city (before ',' content is address and after ',' is city)
select SUBSTRING(PropertyAddress,1,LOCATE(',',PropertyAddress)-1) as Address,
SUBSTRING(PropertyAddress,LOCATE(',',PropertyAddress)+1, LENGTH(PropertyAddress)) as City 
from housing_raw;

-- Adding col to actual table:
ALTER TABLE housing_raw
ADD COLUMN PropertySplitAddress VARCHAR(250);

UPDATE housing_raw
SET PropertySplitAddress  = SUBSTRING(PropertyAddress,1,LOCATE(',',PropertyAddress)-1);

ALTER TABLE housing_raw
ADD COLUMN PropertySplitCity VARCHAR(250);

UPDATE housing_raw
SET PropertySplitCity = SUBSTRING(PropertyAddress,LOCATE(',',PropertyAddress)+1, LENGTH(PropertyAddress));

-- verificatoin:
SELECT * FROM housing_raw
LIMIT 1000;


-- -------------------------------------------- -- 
-- CHAGNING 'Y' and 'N' to 'Yes' and 'No' in 'soldAsVacant field'

select SoldAsVacant,
CASE
    when SoldAsVacant='N' then 'No'
    when SoldAsVacant='Y' then 'Yes'
    ELSE SoldAsVacant
END
from housing_raw
LIMIT 1000;

UPDATE housing_raw
SET SoldAsVacant = CASE
    when SoldAsVacant='N' then 'No'
    when SoldAsVacant='Y' then 'Yes'
    ELSE SoldAsVacant
END;

-- verification  - output count = 0
SELECT COUNT(*) from housing_raw 
where SoldAsVacant = 'N' OR SoldAsVacant='Y';


-- -------------------------------------------------------- -- 

-- REMOVING DUPLICATES
-- Retriving all duplicates (viewing purpose)
WITH RowNumCTE AS (
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY ParcelID,
                         PropertyAddress,
                         SalePrice,
                         SaleDate,
                         LegalReference
            ORDER BY UniqueID
        ) AS row_num
    FROM housing_raw
)
SELECT *
FROM RowNumCTE
WHERE row_num > 1
ORDER BY PropertyAddress;

-- DELETING Duplicates from the TABLE
-- CTE are not updatable thus subquery used to delete duplicate records

DELETE FROM housing_raw
WHERE UniqueID IN (
    SELECT UniqueID
    FROM (
        SELECT UniqueID,
            ROW_NUMBER() OVER (
                PARTITION BY ParcelID,
                             PropertyAddress,
                             SalePrice,
                             SaleDate,
                             LegalReference
                ORDER BY UniqueID
            ) AS row_num
        FROM housing_raw
    ) AS DuplicateRows
    WHERE row_num > 1
);

-- ---------------------------------------------------------- -- 

-- DELETING UNUSED COLUMNS
-- Removed columns are : 1) PropertyAddress (as we have seperated address), 2.TaxDistrict

ALTER TABLE housing_raw
DROP COLUMN PropertyAddress;

ALTER TABLE housing_raw
DROP COLUMN TaxDistrict;


