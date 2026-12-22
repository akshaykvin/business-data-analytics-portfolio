
-- ============================================================
-- SCRIPT 09: CORRECTED DATA IMPORT AND VALIDATION
-- Database: SuperstoreDB
-- ============================================================

USE SuperstoreDB;
GO

-- ============================================================
-- PART 1: PRE-IMPORT READINESS CHECKS
-- ============================================================

-- Objective: Confirm staging table record count and Row ID uniqueness.

SELECT
    COUNT(*) AS Staging_Records,
    COUNT(DISTINCT [Row ID]) AS Unique_Row_IDs
FROM dbo.Orders_Staging;
GO

-- Objective: Check whether staging data contains invalid conversions.

SELECT
    SUM(CASE WHEN TRY_CONVERT(INT, [Row ID]) IS NULL
        THEN 1 ELSE 0 END) AS Invalid_Row_IDs,

    SUM(CASE WHEN TRY_CONVERT(DATETIME2, [Order Date], 23) IS NULL
        THEN 1 ELSE 0 END) AS Invalid_Order_Dates,

    SUM(CASE WHEN TRY_CONVERT(DATETIME2, [Ship Date], 23) IS NULL
        THEN 1 ELSE 0 END) AS Invalid_Ship_Dates,

    SUM(CASE WHEN TRY_CONVERT(DECIMAL(18,4), [Sales]) IS NULL
        THEN 1 ELSE 0 END) AS Invalid_Sales,

    SUM(CASE WHEN TRY_CONVERT(INT, [Quantity]) IS NULL
        THEN 1 ELSE 0 END) AS Invalid_Quantities,

    SUM(CASE WHEN TRY_CONVERT(DECIMAL(9,4), [Discount]) IS NULL
        THEN 1 ELSE 0 END) AS Invalid_Discounts,

    SUM(CASE WHEN TRY_CONVERT(DECIMAL(18,4), [Profit]) IS NULL
        THEN 1 ELSE 0 END) AS Invalid_Profits,

    SUM(CASE WHEN TRY_CONVERT(INT, [Order Year]) IS NULL
        THEN 1 ELSE 0 END) AS Invalid_Order_Years,

    SUM(CASE WHEN TRY_CONVERT(DATE, [Order Month], 23) IS NULL
        THEN 1 ELSE 0 END) AS Invalid_Order_Months,

    SUM(CASE WHEN TRY_CONVERT(INT, [Shipping Days]) IS NULL
        THEN 1 ELSE 0 END) AS Invalid_Shipping_Days

FROM dbo.Orders_Staging;
GO


-- ============================================================
-- PART 2: CORRECTED TABLE RELOAD
-- ============================================================

-- Objective: Replace corrected table data with one validated
-- copy from staging, using a transaction for rollback protection.

DECLARE @ExpectedRows INT;
DECLARE @FinalRows INT;
DECLARE @UniqueRows INT;
DECLARE @MissingPostalCodes INT;

SELECT @ExpectedRows = COUNT(*)
FROM dbo.Orders_Staging;

IF @ExpectedRows = 0
BEGIN
    RAISERROR('Staging table is empty.', 16, 1);
    RETURN;
END;

IF @ExpectedRows <>
(
    SELECT COUNT(DISTINCT [Row ID])
    FROM dbo.Orders_Staging
)
BEGIN
    RAISERROR('Duplicate Row IDs found in staging.', 16, 1);
    RETURN;
END;

IF EXISTS
(
    SELECT 1
    FROM dbo.Orders_Staging
    WHERE TRY_CONVERT(INT, [Row ID]) IS NULL
       OR TRY_CONVERT(DATETIME2, [Order Date], 23) IS NULL
       OR TRY_CONVERT(DATETIME2, [Ship Date], 23) IS NULL
       OR TRY_CONVERT(DECIMAL(18,4), [Sales]) IS NULL
       OR TRY_CONVERT(INT, [Quantity]) IS NULL
       OR TRY_CONVERT(DECIMAL(9,4), [Discount]) IS NULL
       OR TRY_CONVERT(DECIMAL(18,4), [Profit]) IS NULL
       OR TRY_CONVERT(INT, [Order Year]) IS NULL
       OR TRY_CONVERT(DATE, [Order Month], 23) IS NULL
       OR TRY_CONVERT(INT, [Shipping Days]) IS NULL
)
BEGIN
    RAISERROR('Invalid data conversion found. Reload cancelled.', 16, 1);
    RETURN;
END;

BEGIN TRY
    BEGIN TRANSACTION;

    DELETE FROM dbo.Orders_Corrected;

    INSERT INTO dbo.Orders_Corrected
    (
        [Row ID], [Order ID], [Order Date], [Ship Date], [Ship Mode],
        [Customer ID], [Customer Name], [Segment], [Country/Region], [City],
        [State/Province], [Postal Code], [Region], [Product ID], [Category],
        [Sub-Category], [Product Name], [Sales], [Quantity], [Discount],
        [Profit], [Order Year], [Order Month], [Shipping Days], [Return Status]
    )
    SELECT
        TRY_CONVERT(INT, [Row ID]),
        [Order ID],
        TRY_CONVERT(DATETIME2, [Order Date], 23),
        TRY_CONVERT(DATETIME2, [Ship Date], 23),
        [Ship Mode],
        [Customer ID],
        [Customer Name],
        [Segment],
        [Country/Region],
        [City],
        [State/Province],
        [Postal Code],
        [Region],
        [Product ID],
        [Category],
        [Sub-Category],
        [Product Name],
        TRY_CONVERT(DECIMAL(18,4), [Sales]),
        TRY_CONVERT(INT, [Quantity]),
        TRY_CONVERT(DECIMAL(9,4), [Discount]),
        TRY_CONVERT(DECIMAL(18,4), [Profit]),
        TRY_CONVERT(INT, [Order Year]),
        TRY_CONVERT(DATE, [Order Month], 23),
        TRY_CONVERT(INT, [Shipping Days]),
        [Return Status]
    FROM dbo.Orders_Staging;

    SELECT
        @FinalRows = COUNT(*),
        @UniqueRows = COUNT(DISTINCT [Row ID]),
        @MissingPostalCodes = SUM(
            CASE
                WHEN [Postal Code] IS NULL
                  OR LTRIM(RTRIM([Postal Code])) = ''
                THEN 1 ELSE 0
            END
        )
    FROM dbo.Orders_Corrected;

    IF @FinalRows = @ExpectedRows
       AND @UniqueRows = @ExpectedRows
       AND @MissingPostalCodes = 0
    BEGIN
        COMMIT TRANSACTION;

        SELECT
            @ExpectedRows AS Expected_Records,
            @FinalRows AS Corrected_Records,
            @UniqueRows AS Unique_Row_IDs,
            @MissingPostalCodes AS Missing_Postal_Codes,
            'Correction Successful' AS Status;
    END
    ELSE
    BEGIN
        ROLLBACK TRANSACTION;

        RAISERROR(
            'Final validation failed. Transaction rolled back.',
            16,
            1
        );
    END;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    SELECT
        ERROR_NUMBER() AS Error_Number,
        ERROR_MESSAGE() AS Error_Message;
END CATCH;
GO

-- ============================================================
-- PART 3: FINAL CORRECTED TABLE VALIDATION
-- ============================================================

-- Objective: Validate corrected records, postal codes,
-- financial totals, and transaction date range.

SELECT
    COUNT(*) AS Total_Records,
    COUNT(DISTINCT [Row ID]) AS Unique_Row_IDs,

    SUM(CASE
        WHEN [Postal Code] IS NULL
          OR LTRIM(RTRIM([Postal Code])) = ''
        THEN 1 ELSE 0
    END) AS Missing_Postal_Codes,

    SUM([Sales]) AS Total_Sales,
    SUM([Profit]) AS Total_Profit,
    MIN([Order Date]) AS First_Order_Date,
    MAX([Order Date]) AS Last_Order_Date

FROM dbo.Orders_Corrected;
GO

-- Objective: Inspect corrected table structure and constraints.

EXEC sp_help 'dbo.Orders_Corrected';
GO

-- ============================================================
-- PART 4: STAGING VIEW UPDATE AND VALIDATION
-- ============================================================

-- Objective: Update the staging view to use the corrected table.

CREATE OR ALTER VIEW dbo.vw_Orders_Stage AS
SELECT
    [Row ID],
    [Order ID],
    [Order Date],
    [Ship Date],
    [Ship Mode],
    [Customer ID],
    [Customer Name],
    [Segment],
    [Country/Region],
    [City],
    [State/Province],
    [Postal Code],
    [Region],
    [Product ID],
    [Category],
    [Sub-Category],
    [Product Name],
    [Sales],
    [Quantity],
    [Discount],
    [Profit],
    [Order Year],
    [Order Month],
    [Shipping Days],
    [Return Status]
FROM dbo.Orders_Corrected;
GO

-- Objective: Validate the updated view against corrected data.

SELECT
    COUNT(*) AS Total_Records,
    COUNT(DISTINCT [Row ID]) AS Unique_Row_IDs,

    SUM(CASE
        WHEN [Postal Code] IS NULL
          OR LTRIM(RTRIM([Postal Code])) = ''
        THEN 1 ELSE 0
    END) AS Missing_Postal_Codes,

    SUM([Sales]) AS Total_Sales,
    SUM([Profit]) AS Total_Profit

FROM dbo.vw_Orders_Stage;
GO

-- ============================================================
-- PART 5: ORIGINAL TABLE AND BACKUP PRESERVATION CHECKS
-- ============================================================

-- Objective: Verify record counts across all project tables.

SELECT
    (SELECT COUNT(*) FROM dbo.[Orders$])
        AS Original_Table_Records,

    (SELECT COUNT(*) FROM dbo.Orders_Import_Backup_20261209)
        AS Backup_Table_Records,

    (SELECT COUNT(*) FROM dbo.Orders_Staging)
        AS Staging_Table_Records,

    (SELECT COUNT(*) FROM dbo.Orders_Corrected)
        AS Corrected_Table_Records;
GO

-- Objective: Compare postal code completeness in original
-- and backup tables.

SELECT
    'Original Table' AS Table_Name,
    COUNT(*) AS Total_Records,
    SUM(CASE WHEN [Postal Code] IS NULL
        THEN 1 ELSE 0 END) AS Missing_Postal_Codes
FROM dbo.[Orders$]

UNION ALL

SELECT
    'Backup Table',
    COUNT(*),
    SUM(CASE WHEN [Postal Code] IS NULL
        THEN 1 ELSE 0 END)
FROM dbo.Orders_Import_Backup_20261209;
GO

-- Objective: Identify database objects referencing the original table.

SELECT
    OBJECT_SCHEMA_NAME(d.referencing_id) AS Schema_Name,
    OBJECT_NAME(d.referencing_id) AS Object_Name,
    o.type_desc AS Object_Type
FROM sys.sql_expression_dependencies AS d
JOIN sys.objects AS o
    ON d.referencing_id = o.object_id
WHERE d.referenced_id = OBJECT_ID('dbo.Orders$');
GO

-- Objective: Investigate duplicate records and missing postal codes
-- in the existing backup table.

SELECT
    COUNT(*) AS Total_Records,
    COUNT(DISTINCT [Row ID]) AS Unique_Row_IDs,
    SUM(CASE
        WHEN [Postal Code] IS NULL THEN 1
        ELSE 0
    END) AS Missing_Postal_Codes
FROM dbo.Orders_Import_Backup_20261209;
GO

-- ============================================================
-- END OF SCRIPT 09
-- ============================================================
