-- =====================================================
-- DATABASE CREATION
-- Purpose: Create the project database if it does not
--          already exist.
-- =====================================================

IF DB_ID('SuperstoreDB') IS NULL
BEGIN
    EXEC('CREATE DATABASE SuperstoreDB');
END;
GO

USE SuperstoreDB;
GO

SELECT
    COUNT(*) AS Total_Rows,
    COUNT(DISTINCT [Row ID]) AS Unique_Row_IDs,
    COUNT(DISTINCT [Order ID]) AS Unique_Order_IDs
FROM dbo.[Orders$];

SELECT
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'dbo'
  AND TABLE_NAME = 'Orders$'
ORDER BY ORDINAL_POSITION;

SELECT
    COUNT(*) AS Total_Rows,
    COUNT(F26) AS Non_Null_F26,
    COUNT(DISTINCT F26) AS Unique_F26_Values
FROM dbo.[Orders$];

SELECT TOP 20
    F26
FROM dbo.[Orders$]
WHERE F26 IS NOT NULL;

SELECT
    [Row ID],
    [Order ID],
    F26
FROM dbo.[Orders$]
WHERE F26 IS NOT NULL
ORDER BY [Row ID];

-- =====================================================
-- DATABASE SETUP AND INITIAL INSPECTION COMPLETED
-- =====================================================