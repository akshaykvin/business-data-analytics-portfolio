USE SuperstoreDB;
GO

SELECT
    COUNT(*) AS Total_Records,
    SUM(CASE
        WHEN [Postal Code] IS NULL THEN 1
        ELSE 0
    END) AS Null_Postal_Codes,
    SUM(CASE
        WHEN LTRIM(RTRIM(CAST([Postal Code] AS VARCHAR(50)))) = ''
        THEN 1
        ELSE 0
    END) AS Blank_Postal_Codes
FROM dbo.vw_Orders_Stage;

USE SuperstoreDB;
GO

SELECT
    [Row ID],
    [Order ID],
    [Customer ID],
    [City],
    [State/Province],
    [Postal Code]
FROM dbo.vw_Orders_Stage
WHERE [Postal Code] IS NULL
ORDER BY [Row ID];

USE SuperstoreDB;
GO

SELECT
    'Orders$' AS Source_Table,
    COUNT(*) AS Total_Records,
    SUM(CASE WHEN [Postal Code] IS NULL THEN 1 ELSE 0 END) AS Null_Postal_Codes
FROM dbo.[Orders$]

UNION ALL

SELECT
    'vw_Orders_Stage',
    COUNT(*),
    SUM(CASE WHEN [Postal Code] IS NULL THEN 1 ELSE 0 END)
FROM dbo.vw_Orders_Stage;

USE SuperstoreDB;
GO

SELECT
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'dbo'
  AND TABLE_NAME = 'Orders$'
  AND COLUMN_NAME = 'Postal Code';

  USE SuperstoreDB;
GO

SELECT TOP 20
    [Row ID],
    [City],
    [State/Province],
    [Postal Code]
FROM dbo.[Orders$]
WHERE [Postal Code] IS NULL
ORDER BY [Row ID];

USE SuperstoreDB;
GO

SELECT
    COUNT(*) AS Total_Records,
    SUM(CASE WHEN [Postal Code] IS NULL THEN 1 ELSE 0 END) AS Null_Postal_Codes,
    SUM(CASE WHEN [Postal Code] IS NOT NULL THEN 1 ELSE 0 END) AS Non_Null_Postal_Codes
FROM dbo.[Orders$];

SELECT TOP 20
    [Row ID],
    [City],
    [State/Province],
    [Postal Code]
FROM dbo.[Orders$]
WHERE [City] = 'Burlington'
  AND [State/Province] = 'Vermont'
ORDER BY [Row ID];

USE SuperstoreDB;
GO

SELECT TOP 30
    [Row ID],
    [City],
    [State/Province],
    [Postal Code]
FROM dbo.[Orders$]
WHERE [Postal Code] IS NOT NULL
ORDER BY [Row ID];

USE SuperstoreDB;
GO

SELECT *
INTO dbo.Orders_Import_Backup_20261209
FROM dbo.[Orders$];
GO

SELECT COUNT(*) AS Backup_Records
FROM dbo.Orders_Import_Backup_20261209;


USE SuperstoreDB;
GO

SELECT
    COUNT(*) AS Backup_Records,
    SUM(CASE WHEN [Postal Code] IS NULL THEN 1 ELSE 0 END) AS Null_Postal_Codes
FROM dbo.Orders_Import_Backup_20261209;

USE SuperstoreDB;
GO

INSERT INTO dbo.Orders_Import_Backup_20261209
SELECT *
FROM dbo.[Orders$];
GO

SELECT
    COUNT(*) AS Backup_Records,
    SUM(CASE WHEN [Postal Code] IS NULL THEN 1 ELSE 0 END) AS Null_Postal_Codes
FROM dbo.Orders_Import_Backup_20261209;

USE SuperstoreDB;
GO

EXEC sp_help 'dbo.Orders$';

USE SuperstoreDB;
GO

CREATE TABLE dbo.Orders_Corrected
(
    [Row ID] INT,
    [Order ID] NVARCHAR(50),
    [Order Date] DATETIME2,
    [Ship Date] DATETIME2,
    [Ship Mode] NVARCHAR(50),
    [Customer ID] NVARCHAR(50),
    [Customer Name] NVARCHAR(100),
    [Segment] NVARCHAR(50),
    [Country/Region] NVARCHAR(100),
    [City] NVARCHAR(100),
    [State/Province] NVARCHAR(100),
    [Postal Code] NVARCHAR(20),
    [Region] NVARCHAR(50),
    [Product ID] NVARCHAR(50),
    [Category] NVARCHAR(50),
    [Sub-Category] NVARCHAR(50),
    [Product Name] NVARCHAR(500),
    [Sales] DECIMAL(18,4),
    [Quantity] INT,
    [Discount] DECIMAL(9,4),
    [Profit] DECIMAL(18,4),
    [Order Year] INT,
    [Order Month] DATE,
    [Shipping Days] INT,
    [Return Status] NVARCHAR(10)
);
GO

USE SuperstoreDB;
GO

SELECT COUNT(*) AS Existing_Records
FROM dbo.Orders_Corrected;

EXEC sp_help 'dbo.Orders_Corrected';