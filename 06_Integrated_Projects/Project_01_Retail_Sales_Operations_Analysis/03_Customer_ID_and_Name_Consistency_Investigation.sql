-- =====================================================
-- CUSTOMER ID DISCREPANCY INVESTIGATION

-- Purpose: Inspect the customer details for Row ID 608
--          to investigate the blank Customer ID found
--          during data quality validation.
-- =====================================================

USE SuperstoreDB;
GO

SELECT
    [Row ID],
    [Order ID],
    [Customer ID],
    [Customer Name],
    [Product ID]
FROM dbo.vw_Orders_Stage
WHERE [Row ID] = 608;

-- Purpose: Examine all transaction rows belonging to
--          the affected order to verify customer ID
--          consistency.

USE SuperstoreDB;
GO

SELECT
    [Row ID],
    [Order ID],
    [Customer ID],
    [Customer Name],
    [Product ID]
FROM dbo.vw_Orders_Stage
WHERE [Order ID] = 'US-2023-160262'
ORDER BY [Row ID];

-- Blank Customer ID Verification
-- Purpose: Identify all transaction records with missing
--          or blank Customer IDs.

USE SuperstoreDB;
GO

SELECT
    COUNT(*) AS Blank_Customer_ID_Rows
FROM dbo.vw_Orders_Stage
WHERE [Customer ID] IS NULL
   OR LTRIM(RTRIM([Customer ID])) = '';

SELECT
    [Row ID],
    [Order ID],
    [Customer ID],
    [Customer Name]
FROM dbo.vw_Orders_Stage
WHERE [Customer ID] IS NULL
   OR LTRIM(RTRIM([Customer ID])) = ''
ORDER BY [Row ID];

-- Customer ID and Customer Name Consistency
-- Purpose: Identify Customer IDs associated with
--          multiple customer names.

SELECT
    [Customer ID],
    COUNT(DISTINCT [Customer Name]) AS Distinct_Customer_Names
FROM dbo.vw_Orders_Stage
WHERE [Customer ID] IS NOT NULL
  AND LTRIM(RTRIM([Customer ID])) <> ''
GROUP BY [Customer ID]
HAVING COUNT(DISTINCT [Customer Name]) > 1
ORDER BY Distinct_Customer_Names DESC;

-- Customer Name and Customer ID Consistency
-- Purpose: Identify customer names associated with
--          multiple Customer IDs.

SELECT
    [Customer Name],
    COUNT(DISTINCT [Customer ID]) AS Distinct_Customer_IDs
FROM dbo.vw_Orders_Stage
WHERE [Customer ID] IS NOT NULL
  AND LTRIM(RTRIM([Customer ID])) <> ''
GROUP BY [Customer Name]
HAVING COUNT(DISTINCT [Customer ID]) > 1
ORDER BY Distinct_Customer_IDs DESC;

-- Harry Olson Customer ID Investigation
-- Purpose: Examine the five Customer IDs associated
--          with Harry Olson.

SELECT
    [Customer ID],
    COUNT(*) AS Transaction_Rows,
    COUNT(DISTINCT [Order ID]) AS Distinct_Orders
FROM dbo.vw_Orders_Stage
WHERE [Customer Name] = 'Harry Olson'
GROUP BY [Customer ID]
ORDER BY [Customer ID];

-- Harry Olson Transaction History
-- Purpose: Compare orders and products associated
--          with the five Customer IDs.

SELECT
    [Customer ID],
    [Order ID],
    [Order Date],
    [Product ID],
    [Product Name],
    Sales,
    Quantity,
    Profit
FROM dbo.vw_Orders_Stage
WHERE [Customer Name] = 'Harry Olson'
ORDER BY [Customer ID], [Order Date], [Order ID];

-- Harry Olson Repeated Order Comparison
-- Purpose: Compare transaction details across the two
--          orders associated with five customer IDs.

SELECT
    [Order ID],
    COUNT(*) AS Transaction_Rows,
    COUNT(DISTINCT [Customer ID]) AS Distinct_Customer_IDs,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit,
    SUM(Quantity) AS Total_Quantity
FROM dbo.vw_Orders_Stage
WHERE [Order ID] IN (
    'CA-2025-121465',
    'CA-2026-130494'
)
GROUP BY [Order ID]
ORDER BY [Order ID];

-- Harry Olson Order-Level Transaction Comparison
-- Purpose: Compare individual product lines across
--          the two matching orders.

SELECT
    [Customer ID],
    [Product ID],
    [Product Name],
    Quantity,
    Sales,
    Profit
FROM dbo.vw_Orders_Stage
WHERE [Order ID] IN (
    'CA-2025-121465',
    'CA-2026-130494'
)
ORDER BY
    [Customer ID],
    [Order ID];

-- Harry Olson Order Attribute Comparison
-- Purpose: Compare order dates and shipping details
--          across the two matching orders.

SELECT DISTINCT
    [Order ID],
    [Order Date],
    [Ship Date],
    [Ship Mode],
    [Customer Name],
    Segment,
    [Region]
FROM dbo.vw_Orders_Stage
WHERE [Order ID] IN (
    'CA-2025-121465',
    'CA-2026-130494'
)
ORDER BY [Order ID];

-- Harry Olson: Fifth Customer ID Investigation
-- Purpose: Examine the two transactions associated
--          with Customer ID HO-15230.

SELECT
    [Customer ID],
    [Order ID],
    [Order Date],
    [Product ID],
    [Product Name],
    Quantity,
    Sales,
    Profit
FROM dbo.vw_Orders_Stage
WHERE [Customer ID] = 'HO-15230'
ORDER BY [Order Date];

