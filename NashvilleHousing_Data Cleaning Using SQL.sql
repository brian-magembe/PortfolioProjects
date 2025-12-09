USE Portfolio_Fixed_D;

--  Cleaning data in SQL Queries

-- Reading the data

SELECT * 
FROM dbo.NashvilleHousing_Data;

-- Standardize the Date format to remove noise(time has no meaning)

SELECT SaleDate , CONVERT (Date, SaleDate) 
FROM dbo.NashvilleHousing_Data;

UPDATE NashvilleHousing_Data
SET SaleDate = CONVERT (Date, SaleDate)

-- Add new column SaleDateConverted with correct data type

ALTER TABLE dbo.NashvilleHousing_Data
ADD SaleDateConverted DATE;  

 -- Update new column with date-only values

UPDATE dbo.NashvilleHousing_Data
SET SaleDateConverted = CONVERT(DATE, SaleDate); 


SELECT *  FROM dbo.NashvilleHousing_Data;


-- delete one of the saledate column from the table
ALTER TABLE dbo.NashvilleHousing_Data
DROP COLUMN SaleDate;


-- Populate Property Address data(the parcel id and property address matches)
SELECT *
FROM dbo.NashvilleHousing_Data
WHERE PropertyAddress IS NULL;

SELECT a.ParcelID, a.PropertyAddress, b.ParcelID, b.PropertyAddress, ISNULL(a.PropertyAddress, b.PropertyAddress) -- we are doing self join to state the condition 
FROM dbo.NashvilleHousing_Data a
join dbo.NashvilleHousing_Data b
	ON a.ParcelID = b.ParcelID
	AND a.[UniqueID ] <> b.[UniqueID ]

Update a
SET PropertyAddress = ISNULL(a.PropertyAddress, b.PropertyAddress)
FROM dbo.NashvilleHousing_Data a
join dbo.NashvilleHousing_Data b
	ON a.ParcelID = b.ParcelID
	AND a.[UniqueID ] <> b.[UniqueID ]


-- Breaking out address into columns(Address, City , State) using SUBSTRING
SELECT PropertyAddress
FROM dbo.NashvilleHousing_Data;

SELECT SUBSTRING(PropertyAddress, 1, CHARINDEX(',', PropertyAddress) - 1) AS Address1,
SUBSTRING(PropertyAddress, CHARINDEX(',', PropertyAddress) + 1, LEN(PropertyAddress)) AS Address
FROM dbo.NashvilleHousing_Data;


ALTER TABLE dbo.NashvilleHousing_Data
ADD PropertySplitAddress Nvarchar(255);  


UPDATE dbo.NashvilleHousing_Data
SET PropertySplitAddress = SUBSTRING(PropertyAddress, 1, CHARINDEX(',', PropertyAddress) - 1); 


ALTER TABLE dbo.NashvilleHousing_Data
ADD PropertySplitCity Nvarchar(255);  


UPDATE dbo.NashvilleHousing_Data
SET PropertySplitCity = SUBSTRING(PropertyAddress, CHARINDEX(',', PropertyAddress) + 1, LEN(PropertyAddress)); 

SELECT *
FROM dbo.NashvilleHousing_Data;

-- Breaking out OwnerAddress into columns(Address, City , State) USING parsename
SELECT OwnerAddress
FROM dbo.NashvilleHousing_Data;

SELECT 
PARSENAME(REPLACE(OwnerAddress,',','.'), 3) ,-- parsename starting counting from last string
PARSENAME(REPLACE(OwnerAddress,',','.'), 2),
PARSENAME(REPLACE(OwnerAddress,',','.'), 1)
FROM dbo.NashvilleHousing_Data;

ALTER TABLE dbo.NashvilleHousing_Data --- addding more than 1 column at ones
ADD OwnerSplitAddress NVARCHAR(255),
    OwnerSplitCity NVARCHAR(255),
    OwnerSplitState NVARCHAR(255);

UPDATE dbo.NashvilleHousing_Data  -- updating columns in tables
SET OwnerSplitAddress = PARSENAME(REPLACE(OwnerAddress, ',', '.'), 3),
    OwnerSplitCity    = PARSENAME(REPLACE(OwnerAddress, ',', '.'), 2),
    OwnerSplitState   = PARSENAME(REPLACE(OwnerAddress, ',', '.'), 1);

SELECT TOP 5 *
FROM dbo.NashvilleHousing_Data;


-- change Y to YES and N to NO in "Sold as vacant" we use CASE Statement
-- ALTER TABLE if you are adding a new column
SELECT DISTINCT(SoldAsVacant),Count(SoldAsVacant) AS count_SoldVacant
FROM dbo.NashvilleHousing_Data
GROUP BY SoldAsVacant
ORDER BY 2;

SELECT SoldAsVacant,
	CASE WHEN SoldAsVacant = 'Y' THEN 'Yes'
		 WHEN SoldAsVacant = 'N' THEN 'No'
		 ELSE SoldAsVacant
		 END
FROM NashvilleHousing_Data

UPDATE NashvilleHousing_Data
SET SoldAsVacant =  CASE WHEN SoldAsVacant = 'Y' THEN 'Yes'
		 WHEN SoldAsVacant = 'N' THEN 'No'
		 ELSE SoldAsVacant
		 END

SELECT DISTINCT(SOLDASVACANT), COUNT(SoldAsVacant) -- Counterchecking
FROM NashvilleHousing_Data
GROUP BY SoldAsVacant

-- Remove Duplicates
-- we will write a window function then change it to CTE so that we can give out a condition
--tells SQL which rows should be considered “the same”

SELECT  *,
	ROW_NUMBER () OVER (
	PARTITION BY  ParcelID,
				 SalePrice,
				 SaleDateConverted,
				 LegalReference
				 ORDER BY
					UniqueID
					) rn
FROM NashvilleHousing_Data;



-- subquery to filer to show dupliactes
SELECT *
FROM ( SELECT  *,
	ROW_NUMBER () OVER (
	PARTITION BY  ParcelID,
				 SalePrice,
				 SaleDateConverted,
				 LegalReference
				 ORDER BY
					UniqueID
					) rn
FROM NashvilleHousing_Data) AS RankedHousing
WHERE rn > 1

-- alternatively we can use cte
WITH RankedHousing as (
SELECT  *,
	ROW_NUMBER () OVER (
	PARTITION BY  ParcelID,
				 SalePrice,
				 SaleDateConverted,
				 LegalReference
				 ORDER BY
					UniqueID
					) rn
FROM NashvilleHousing_Data
)

SELECT * -- you replace DELETE, if you want to delete the duplicates
FROM RankedHousing
WHERE rn > 1

-- Deleting unused columns
SELECT * 
FROM NashvilleHousing_Data;


ALTER TABLE NashvilleHousing_Data
DELETE 







