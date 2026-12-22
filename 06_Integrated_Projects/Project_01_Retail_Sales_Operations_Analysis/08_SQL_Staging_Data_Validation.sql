
-- =========================================================
-- 1. STAGING TABLE IMPORT VALIDATION
-- Objective: Validate the staging table import by checking
-- total records, missing postal codes, and maximum product
-- name length.
-- =========================================================

USE SuperstoreDB;
GO

SELECT
    COUNT(*) AS Total_Records,
    SUM(CASE
        WHEN [Postal Code] IS NULL
          OR LTRIM(RTRIM([Postal Code])) = ''
        THEN 1 ELSE 0
    END) AS Missing_Postal_Codes,
    MAX(LEN([Product Name])) AS Longest_Product_Name
FROM dbo.Orders_Staging;
GO


-- =========================================================
-- 2. STAGING DATA TYPE INSPECTION
-- Objective: Inspect sample date and numeric values in the
-- staging table before SQL data type conversion.
-- =========================================================

SELECT TOP (10)
    [Order Date],
    [Ship Date],
    [Order Month],
    [Sales],
    [Quantity],
    [Discount],
    [Profit],
    [Order Year],
    [Shipping Days]
FROM dbo.Orders_Staging;
GO


-- =========================================================
-- 3. STAGING DATA CONVERSION VALIDATION
-- Objective: Identify values that cannot be converted into
-- the intended SQL date, integer, and decimal data types.
-- =========================================================

SELECT
    SUM(CASE WHEN TRY_CONVERT(int, [Row ID]) IS NULL
        THEN 1 ELSE 0 END) AS Invalid_Row_ID,

    SUM(CASE WHEN TRY_CONVERT(date, [Order Date], 23) IS NULL
        THEN 1 ELSE 0 END) AS Invalid_Order_Date,

    SUM(CASE WHEN TRY_CONVERT(date, [Ship Date], 23) IS NULL
        THEN 1 ELSE 0 END) AS Invalid_Ship_Date,

    SUM(CASE WHEN TRY_CONVERT(date, [Order Month], 23) IS NULL
        THEN 1 ELSE 0 END) AS Invalid_Order_Month,

    SUM(CASE WHEN TRY_CONVERT(decimal(18,4), [Sales]) IS NULL
        THEN 1 ELSE 0 END) AS Invalid_Sales,

    SUM(CASE WHEN TRY_CONVERT(int, [Quantity]) IS NULL
        THEN 1 ELSE 0 END) AS Invalid_Quantity,

    SUM(CASE WHEN TRY_CONVERT(decimal(9,4), [Discount]) IS NULL
        THEN 1 ELSE 0 END) AS Invalid_Discount,

    SUM(CASE WHEN TRY_CONVERT(decimal(18,4), [Profit]) IS NULL
        THEN 1 ELSE 0 END) AS Invalid_Profit,

    SUM(CASE WHEN TRY_CONVERT(int, [Order Year]) IS NULL
        THEN 1 ELSE 0 END) AS Invalid_Order_Year,

    SUM(CASE WHEN TRY_CONVERT(int, [Shipping Days]) IS NULL
        THEN 1 ELSE 0 END) AS Invalid_Shipping_Days

FROM dbo.Orders_Staging;
GO
