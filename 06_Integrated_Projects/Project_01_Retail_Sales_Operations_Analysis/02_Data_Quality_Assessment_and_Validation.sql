-- =====================================================
-- PROJECT: RETAIL SALES & PROFITABILITY ANALYSIS
-- =====================================================
-- Project Focus: Analyse retail sales, profitability,
--                discount patterns and regional
--                performance using SQL Server.
--
-- Dataset: Superstore
-- Database: SuperstoreDB
-- SQL Environment: Microsoft SQL Server
--
-- Overall Objective:
-- Evaluate business performance, identify loss-making
-- areas, investigate profitability patterns and derive
-- data-driven insights to support business decisions.
--
-- =====================================================
-- DATABASE CONTEXT
-- =====================================================

USE SuperstoreDB;

GO

-- STAGING VIEW CREATION
-- Purpose: Create a staging view that excludes the
--          non-transaction F26 column.

CREATE OR ALTER VIEW dbo.vw_Orders_Stage
AS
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
FROM dbo.[Orders$];

GO

-- STAGING VIEW VALIDATION
-- Purpose: Verify total records and unique Row IDs
--          and Order IDs in the staging view.

SELECT
    COUNT(*) AS Total_Rows,
    COUNT(DISTINCT [Row ID]) AS Unique_Row_IDs,
    COUNT(DISTINCT [Order ID]) AS Unique_Order_IDs
FROM dbo.vw_Orders_Stage;

-- NULL VALUE VALIDATION
-- Purpose: Identify missing values across all 25
--          columns in the staging view.

SELECT
    COUNT(*) AS Total_Rows,
    COUNT(*) - COUNT([Row ID]) AS Null_Row_ID,
    COUNT(*) - COUNT([Order ID]) AS Null_Order_ID,
    COUNT(*) - COUNT([Order Date]) AS Null_Order_Date,
    COUNT(*) - COUNT([Ship Date]) AS Null_Ship_Date,
    COUNT(*) - COUNT([Ship Mode]) AS Null_Ship_Mode,
    COUNT(*) - COUNT([Customer ID]) AS Null_Customer_ID,
    COUNT(*) - COUNT([Customer Name]) AS Null_Customer_Name,
    COUNT(*) - COUNT([Segment]) AS Null_Segment,
    COUNT(*) - COUNT([Country/Region]) AS Null_Country,
    COUNT(*) - COUNT([City]) AS Null_City,
    COUNT(*) - COUNT([State/Province]) AS Null_State,
    COUNT(*) - COUNT([Postal Code]) AS Null_Postal_Code,
    COUNT(*) - COUNT([Region]) AS Null_Region,
    COUNT(*) - COUNT([Product ID]) AS Null_Product_ID,
    COUNT(*) - COUNT([Category]) AS Null_Category,
    COUNT(*) - COUNT([Sub-Category]) AS Null_Sub_Category,
    COUNT(*) - COUNT([Product Name]) AS Null_Product_Name,
    COUNT(*) - COUNT([Sales]) AS Null_Sales,
    COUNT(*) - COUNT([Quantity]) AS Null_Quantity,
    COUNT(*) - COUNT([Discount]) AS Null_Discount,
    COUNT(*) - COUNT([Profit]) AS Null_Profit,
    COUNT(*) - COUNT([Order Year]) AS Null_Order_Year,
    COUNT(*) - COUNT([Order Month]) AS Null_Order_Month,
    COUNT(*) - COUNT([Shipping Days]) AS Null_Shipping_Days,
    COUNT(*) - COUNT([Return Status]) AS Null_Return_Status
FROM dbo.vw_Orders_Stage;

-- MISSING POSTAL CODE ANALYSIS
-- Purpose: Identify locations affected by missing
--          postal codes and count affected records
--          and orders.

SELECT
    [Country/Region],
    [State/Province],
    [City],
    COUNT(*) AS Missing_Postal_Code_Rows,
    COUNT(DISTINCT [Order ID]) AS Affected_Orders
FROM dbo.vw_Orders_Stage
WHERE [Postal Code] IS NULL
GROUP BY
    [Country/Region],
    [State/Province],
    [City]
ORDER BY Missing_Postal_Code_Rows DESC;

-- ORDER DATE AND SHIP DATE VALIDATION
-- Purpose: Check the chronological relationship between
--          order dates and shipping dates.

SELECT
    COUNT(*) AS Total_Rows,
    SUM(CASE
        WHEN [Ship Date] < [Order Date] THEN 1
        ELSE 0
    END) AS Ship_Date_Before_Order_Date,
    SUM(CASE
        WHEN [Ship Date] = [Order Date] THEN 1
        ELSE 0
    END) AS Same_Day_Shipping,
    SUM(CASE
        WHEN [Ship Date] > [Order Date] THEN 1
        ELSE 0
    END) AS Ship_Date_After_Order_Date
FROM dbo.vw_Orders_Stage;

-- FUTURE SHIP DATE ANALYSIS
-- Reporting Cutoff: 30 November 2026
-- Purpose: Identify shipments scheduled after the
--          reporting cutoff and count affected orders.

SELECT
    COUNT(*) AS Total_Future_Ship_Records,
    COUNT(DISTINCT [Order ID]) AS Affected_Orders,
    MIN([Ship Date]) AS Earliest_Future_Ship_Date,
    MAX([Ship Date]) AS Latest_Future_Ship_Date
FROM dbo.vw_Orders_Stage
WHERE [Ship Date] >= '2026-12-01';

-- FUTURE SHIP DATE RECORD INSPECTION
-- Purpose: Examine individual future-dated shipments
--          to investigate their underlying records.

SELECT TOP 30
    [Row ID],
    [Order ID],
    [Order Date],
    [Ship Date],
    [Ship Mode],
    [City],
    [State/Province],
    [Shipping Days],
    [Return Status]
FROM dbo.vw_Orders_Stage
WHERE [Ship Date] >= '2026-12-01'
ORDER BY [Ship Date];

-- FUTURE ORDER DATE ANALYSIS
-- Reporting Cutoff: 30 November 2026
-- Purpose: Identify orders dated after the reporting
--          cutoff and count affected orders.

SELECT
    COUNT(*) AS Future_Order_Date_Rows,
    COUNT(DISTINCT [Order ID]) AS Affected_Orders,
    MIN([Order Date]) AS Earliest_Future_Order_Date,
    MAX([Order Date]) AS Latest_Future_Order_Date
FROM dbo.vw_Orders_Stage
WHERE [Order Date] >= '2026-12-01';

-- FUTURE ORDER DATE RETURN STATUS ANALYSIS
-- Purpose: Examine the return-status distribution of
--          orders dated after the reporting cutoff.

SELECT
    [Return Status],
    COUNT(*) AS Future_Order_Rows,
    COUNT(DISTINCT [Order ID]) AS Affected_Orders,
    MIN([Order Date]) AS Earliest_Order_Date,
    MAX([Order Date]) AS Latest_Order_Date
FROM dbo.vw_Orders_Stage
WHERE [Order Date] >= '2026-12-01'
GROUP BY [Return Status];

-- FUTURE-DATED RETURNED ORDER INSPECTION
-- Purpose: Examine individual returned-status orders
--          with Order Dates after the reporting cutoff.

SELECT
    [Order ID],
    [Order Date],
    MIN([Ship Date]) AS Earliest_Ship_Date,
    MAX([Ship Date]) AS Latest_Ship_Date,
    COUNT(*) AS Transaction_Rows
FROM dbo.vw_Orders_Stage
WHERE [Order Date] >= '2026-12-01'
  AND [Return Status] = 'Yes'
GROUP BY
    [Order ID],
    [Order Date]
ORDER BY [Order Date], [Order ID];

-- FUTURE-DATED RETURNED ORDER VALIDATION
-- Purpose: Compare future Ship Dates and calculated
--          Shipping Days for returned-status orders.

SELECT
    COUNT(*) AS Total_Rows,
    SUM(CASE
        WHEN [Ship Date] >= '2026-12-01' THEN 1
        ELSE 0
    END) AS Future_Ship_Date_Rows,
    SUM(CASE
        WHEN [Shipping Days] =
             DATEDIFF(DAY, [Order Date], [Ship Date])
        THEN 1
        ELSE 0
    END) AS Matching_Shipping_Days
FROM dbo.vw_Orders_Stage
WHERE [Order Date] >= '2026-12-01'
  AND [Return Status] = 'Yes';

-- ROW ID DUPLICATE CHECK
-- Purpose: Identify any repeated Row IDs in the
--          staging view.

  SELECT
    [Row ID],
    COUNT(*) AS Duplicate_Count
FROM dbo.vw_Orders_Stage
GROUP BY [Row ID]
HAVING COUNT(*) > 1
ORDER BY [Row ID];

-- ORDER AND PRODUCT DUPLICATE CHECK
-- Purpose: Identify repeated Order ID and Product ID
--          combinations for further inspection.

SELECT
    [Order ID],
    [Product ID],
    COUNT(*) AS Duplicate_Count
FROM dbo.vw_Orders_Stage
GROUP BY
    [Order ID],
    [Product ID]
HAVING COUNT(*) > 1
ORDER BY Duplicate_Count DESC;

-- REPEATED ORDER AND PRODUCT RECORD INSPECTION
-- Purpose: Compare transaction details for repeated
--          Order ID and Product ID combinations.

SELECT *
FROM dbo.vw_Orders_Stage
WHERE
    ([Order ID] = 'US-2023-150119' AND [Product ID] = 'FUR-CH-10002965')
    OR ([Order ID] = 'CA-2023-153623' AND [Product ID] = 'FUR-FU-10002501')
    OR ([Order ID] = 'US-2025-137043' AND [Product ID] = 'FUR-FU-10003664')
    OR ([Order ID] = 'CA-2023-123625' AND [Product ID] = 'FUR-FU-10004093')
    OR ([Order ID] = 'US-2024-103135' AND [Product ID] = 'OFF-BI-10000069')
    OR ([Order ID] = 'CA-2023-123625' AND [Product ID] = 'OFF-FA-10000089')
    OR ([Order ID] = 'US-2025-140571' AND [Product ID] = 'OFF-PA-10001954')
    OR ([Order ID] = 'US-2025-129714' AND [Product ID] = 'OFF-PA-10001970')
    OR ([Order ID] = 'US-2026-152912' AND [Product ID] = 'OFF-ST-10003208')
    OR ([Order ID] = 'US-2026-118017' AND [Product ID] = 'TEC-AC-10002006')
    OR ([Order ID] = 'US-2025-123750' AND [Product ID] = 'TEC-AC-10004659')
ORDER BY [Order ID], [Product ID], [Row ID];

-- EXACT DUPLICATE RECORD INSPECTION
-- Purpose: Confirm whether repeated order-product
--          combinations contain identical business data.

SELECT
    [Order ID],
    [Product ID],
    COUNT(*) AS Matching_Rows
FROM dbo.vw_Orders_Stage
WHERE
    ([Order ID] = 'CA-2023-153623'
     AND [Product ID] = 'FUR-FU-10002501')
    OR
    ([Order ID] = 'US-2023-150119'
     AND [Product ID] = 'FUR-CH-10002965')
GROUP BY
    [Order ID],
    [Product ID],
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
HAVING COUNT(*) > 1;

-- REPEATED RECORD IMPACT SUMMARY
-- Purpose: Quantify sales, quantity and profit in the
--          four records identified as exact repeats.

SELECT
    COUNT(*) AS Repeated_Record_Count,
    SUM(Sales) AS Repeated_Sales,
    SUM(Quantity) AS Repeated_Quantity,
    SUM(Profit) AS Repeated_Profit
FROM dbo.vw_Orders_Stage
WHERE [Row ID] IN (391, 392, 1699, 1700);


-- DATASET-WIDE EXACT DUPLICATE CHECK
-- Purpose: Count duplicate groups, affected rows and
--          excess rows across the staging view.


SELECT
    COUNT(*) AS Duplicate_Groups,
    SUM(Duplicate_Count) AS Rows_In_Duplicate_Groups,
    SUM(Duplicate_Count - 1) AS Excess_Rows
FROM
(
    SELECT COUNT(*) AS Duplicate_Count
    FROM dbo.vw_Orders_Stage
    GROUP BY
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
    HAVING COUNT(*) > 1
) AS DuplicateGroups;

-- NUMERIC VALUE VALIDATION
-- Purpose: Check sales, quantity and discount values
--          against basic business-rule boundaries.

SELECT
    COUNT(*) AS Total_Rows,

    SUM(CASE WHEN Sales <= 0 THEN 1 ELSE 0 END)
        AS Non_Positive_Sales,

    SUM(CASE WHEN Quantity <= 0 THEN 1 ELSE 0 END)
        AS Non_Positive_Quantity,

    SUM(CASE WHEN Discount < 0 OR Discount > 0.8 THEN 1 ELSE 0 END)
        AS Invalid_Discount,

    MIN(Discount) AS Minimum_Discount,
    MAX(Discount) AS Maximum_Discount

FROM dbo.vw_Orders_Stage;

-- ORDER YEAR CONSISTENCY CHECK
-- Purpose: Compare the stored Order Year with the
--          year derived from Order Date.

SELECT
    COUNT(*) AS Total_Rows,
    SUM(
        CASE
            WHEN [Order Year] <> YEAR([Order Date])
            THEN 1
            ELSE 0
        END
    ) AS Order_Year_Mismatches
FROM dbo.vw_Orders_Stage;

-- ORDER MONTH CONSISTENCY CHECK
-- Purpose: Compare the stored Order Month with the
--          month and year derived from Order Date.

SELECT
    COUNT(*) AS Total_Rows,
    SUM(
        CASE
            WHEN MONTH([Order Month]) <> MONTH([Order Date])
              OR YEAR([Order Month]) <> YEAR([Order Date])
            THEN 1
            ELSE 0
        END
    ) AS Order_Month_Mismatches
FROM dbo.vw_Orders_Stage;

-- SHIPPING DAYS CONSISTENCY CHECK
-- Purpose: Compare stored Shipping Days with the
--          difference between Order Date and Ship Date.

SELECT
    COUNT(*) AS Total_Rows,
    SUM(
        CASE
            WHEN [Shipping Days] <> DATEDIFF(DAY, [Order Date], [Ship Date])
            THEN 1
            ELSE 0
        END
    ) AS Shipping_Days_Mismatches
FROM dbo.vw_Orders_Stage;

-- RETURN STATUS VALUE DISTRIBUTION
-- Purpose: Count transaction rows by Return Status.

SELECT
    [Return Status],
    COUNT(*) AS Record_Count
FROM dbo.vw_Orders_Stage
GROUP BY [Return Status]
ORDER BY [Return Status];

-- ORDER-LEVEL RETURN STATUS CONSISTENCY
-- Purpose: Identify orders with inconsistent Return
--          Status values across their transaction rows.

SELECT
    [Order ID],
    COUNT(DISTINCT [Return Status]) AS Status_Count
FROM dbo.vw_Orders_Stage
GROUP BY [Order ID]
HAVING COUNT(DISTINCT [Return Status]) > 1;

-- ORDER-LEVEL RETURN ANALYSIS
-- Purpose: Count distinct orders by their consistent
--          Return Status.

SELECT
    [Return Status],
    COUNT(*) AS Order_Count
FROM
(
    SELECT
        [Order ID],
        MAX([Return Status]) AS [Return Status]
    FROM dbo.vw_Orders_Stage
    GROUP BY [Order ID]
) AS OrderStatus
GROUP BY [Return Status]
ORDER BY [Return Status];

-- ROW ID RANGE VALIDATION
-- Purpose: Review the minimum and maximum Row IDs
--          against the total number of records.

SELECT
    MIN([Row ID]) AS Minimum_Row_ID,
    MAX([Row ID]) AS Maximum_Row_ID,
    COUNT(*) AS Total_Rows,
    MAX([Row ID]) - MIN([Row ID]) + 1 AS Expected_ID_Count
FROM dbo.vw_Orders_Stage;

-- PRODUCT ID MAPPING VALIDATION
-- Purpose: Identify Product IDs associated with
--          multiple names, categories or sub-categories.

SELECT
    [Product ID],
    COUNT(DISTINCT [Product Name]) AS Product_Name_Count,
    COUNT(DISTINCT [Category]) AS Category_Count,
    COUNT(DISTINCT [Sub-Category]) AS Sub_Category_Count
FROM dbo.vw_Orders_Stage
GROUP BY [Product ID]
HAVING
    COUNT(DISTINCT [Product Name]) > 1
    OR COUNT(DISTINCT [Category]) > 1
    OR COUNT(DISTINCT [Sub-Category]) > 1;

-- PRODUCT NAME CONFLICT INSPECTION
-- Purpose: Examine product names associated with
--          Product IDs identified as inconsistent.

SELECT
    [Product ID],
    [Product Name],
    COUNT(*) AS Record_Count
FROM dbo.vw_Orders_Stage
WHERE [Product ID] IN
(
    SELECT [Product ID]
    FROM dbo.vw_Orders_Stage
    GROUP BY [Product ID]
    HAVING COUNT(DISTINCT [Product Name]) > 1
)
GROUP BY
    [Product ID],
    [Product Name]
ORDER BY
    [Product ID],
    [Product Name];

-- PRODUCT ID CONSISTENCY SUMMARY
-- Purpose: Count Product IDs with consistent names
--          and Product IDs with name conflicts.

SELECT
    COUNT(*) AS Total_Unique_Product_IDs,

    SUM(
        CASE
            WHEN Product_Name_Count > 1 THEN 1
            ELSE 0
        END
    ) AS Product_IDs_With_Name_Conflicts,

    SUM(
        CASE
            WHEN Product_Name_Count = 1 THEN 1
            ELSE 0
        END
    ) AS Product_IDs_With_Consistent_Names

FROM
(
    SELECT
        [Product ID],
        COUNT(DISTINCT [Product Name]) AS Product_Name_Count
    FROM dbo.vw_Orders_Stage
    GROUP BY [Product ID]
) AS ProductValidation;

-- CUSTOMER ID TO NAME CONSISTENCY CHECK
-- Purpose: Identify Customer IDs associated with
--          multiple Customer Names.

SELECT
    [Customer ID],
    COUNT(DISTINCT [Customer Name]) AS Customer_Name_Count
FROM dbo.vw_Orders_Stage
GROUP BY [Customer ID]
HAVING COUNT(DISTINCT [Customer Name]) > 1;

-- CUSTOMER ID AND NAME COUNTS
-- Purpose: Compare the number of distinct Customer IDs
--          and Customer Names in the staging view.

SELECT
    COUNT(DISTINCT [Customer ID]) AS Unique_Customer_IDs,
    COUNT(DISTINCT [Customer Name]) AS Unique_Customer_Names
FROM dbo.vw_Orders_Stage;

-- CUSTOMER NAME TO ID MAPPING CHECK
-- Purpose: Identify Customer Names associated with
--          multiple Customer IDs.

SELECT
    [Customer Name],
    COUNT(DISTINCT [Customer ID]) AS Customer_ID_Count
FROM dbo.vw_Orders_Stage
GROUP BY [Customer Name]
HAVING COUNT(DISTINCT [Customer ID]) > 1
ORDER BY Customer_ID_Count DESC;

-- =====================================================
-- INTEGER VALUE VALIDATION
-- =====================================================

-- FRACTIONAL ROW ID AND QUANTITY CHECK
-- Purpose: Identify Row IDs or Quantity values
--          containing fractional numbers.

SELECT
    COUNT(*) AS Total_Rows,

    SUM(
        CASE
            WHEN [Row ID] <> FLOOR([Row ID])
            THEN 1
            ELSE 0
        END
    ) AS Fractional_Row_IDs,

    SUM(
        CASE
            WHEN Quantity <> FLOOR(Quantity)
            THEN 1
            ELSE 0
        END
    ) AS Fractional_Quantities

FROM dbo.vw_Orders_Stage;


-- CUSTOMER NAME MAPPING EXCEPTION INSPECTION
-- Purpose: Inspect Customer IDs associated with
--          customer names appearing under multiple IDs.

SELECT DISTINCT
    [Customer Name],
    [Customer ID]
FROM dbo.vw_Orders_Stage
WHERE [Customer Name] IN ('Harry Olson', 'Thomas Seio')
ORDER BY
    [Customer Name],
    [Customer ID];

-- MISSING CUSTOMER ID RECORD INSPECTION
-- Purpose: Inspect transaction records where Thomas Seio
--          has a missing Customer ID.

SELECT
    [Row ID],
    [Order ID],
    [Order Date],
    [Customer Name],
    [Customer ID],
    [Sales],
    [Quantity]
FROM dbo.vw_Orders_Stage
WHERE [Customer Name] = 'Thomas Seio'
  AND ([Customer ID] IS NULL OR LTRIM(RTRIM([Customer ID])) = '')
ORDER BY [Order Date], [Order ID];

-- MISSING CUSTOMER ID ORDER INSPECTION
-- Purpose: Examine all transaction rows belonging to
--          the order with the missing Customer ID.

SELECT
    [Row ID],
    [Order ID],
    [Customer Name],
    [Customer ID],
    [Product ID],
    [Product Name],
    [Sales],
    [Quantity]
FROM dbo.vw_Orders_Stage
WHERE [Order ID] = 'US-2023-160262'
ORDER BY [Row ID];

-- CUSTOMER ID NULL AND BLANK VALIDATION
-- Purpose: Count missing Customer IDs, including
--          NULL and blank or whitespace-only values.

SELECT
    COUNT(*) AS Total_Rows,

    SUM(
        CASE
            WHEN [Customer ID] IS NULL
            THEN 1 ELSE 0
        END
    ) AS Null_Customer_IDs,

    SUM(
        CASE
            WHEN [Customer ID] IS NOT NULL
             AND LTRIM(RTRIM([Customer ID])) = ''
            THEN 1 ELSE 0
        END
    ) AS Blank_Customer_IDs

FROM dbo.vw_Orders_Stage;

-- ORDER-LEVEL CUSTOMER ID CONSISTENCY
-- Purpose: Identify orders containing multiple Customer IDs
--          or a mixture of missing and populated IDs.

SELECT
    [Order ID],
    COUNT(DISTINCT NULLIF(LTRIM(RTRIM([Customer ID])), ''))
        AS Distinct_Customer_IDs,
    SUM(
        CASE
            WHEN NULLIF(LTRIM(RTRIM([Customer ID])), '') IS NULL
            THEN 1 ELSE 0
        END
    ) AS Missing_Customer_ID_Rows
FROM dbo.vw_Orders_Stage
GROUP BY [Order ID]
HAVING
    COUNT(DISTINCT NULLIF(LTRIM(RTRIM([Customer ID])), '')) > 1
    OR SUM(
        CASE
            WHEN NULLIF(LTRIM(RTRIM([Customer ID])), '') IS NULL
            THEN 1 ELSE 0
        END
    ) > 0;

-- ORDER-LEVEL CUSTOMER ID EXCEPTION INSPECTION
-- Purpose: Inspect customer identities and transaction
--          details for orders flagged by the consistency check.

SELECT
    [Order ID],
    [Row ID],
    [Customer Name],
    [Customer ID],
    [Product ID],
    [Sales],
    [Quantity]
FROM dbo.vw_Orders_Stage
WHERE [Order ID] IN
(
    'CA-2025-121465',
    'CA-2026-130494',
    'US-2023-160262'
)
ORDER BY
    [Order ID],
    [Row ID];

-- CUSTOMER ORDER DETAIL COMPARISON
-- Purpose: Compare dates, shipping details and locations
--          of the two orders associated with Harry Olson.

SELECT DISTINCT
    [Order ID],
    [Order Date],
    [Ship Date],
    [Ship Mode],
    [Customer Name],
    [City],
    [State/Province],
    [Region],
    [Country/Region]
FROM dbo.vw_Orders_Stage
WHERE [Order ID] IN
(
    'CA-2025-121465',
    'CA-2026-130494'
)
ORDER BY [Order ID];

-- HARRY OLSON CUSTOMER ID HISTORY
-- Purpose: Examine order counts and transaction records
--          associated with the four Customer IDs.

SELECT
    [Customer ID],
    COUNT(*) AS Transaction_Rows,
    COUNT(DISTINCT [Order ID]) AS Unique_Orders,
    MIN([Order Date]) AS First_Order_Date,
    MAX([Order Date]) AS Last_Order_Date
FROM dbo.vw_Orders_Stage
WHERE [Customer ID] IN
(
    'HO-15231',
    'HO-15232',
    'HO-15233',
    'HO-15234'
)
GROUP BY [Customer ID]
ORDER BY [Customer ID];

-- =====================================================
-- TEXT FIELD BLANK VALUE VALIDATION
-- =====================================================
-- Purpose: Identify blank or whitespace-only values
--          across the dataset's text columns.

SELECT
    COUNT(*) AS Total_Rows,

    SUM(CASE WHEN [Order ID] IS NULL OR LTRIM(RTRIM([Order ID])) = '' THEN 1 ELSE 0 END) AS Blank_Order_ID,
    SUM(CASE WHEN [Ship Mode] IS NULL OR LTRIM(RTRIM([Ship Mode])) = '' THEN 1 ELSE 0 END) AS Blank_Ship_Mode,
    SUM(CASE WHEN [Customer ID] IS NULL OR LTRIM(RTRIM([Customer ID])) = '' THEN 1 ELSE 0 END) AS Blank_Customer_ID,
    SUM(CASE WHEN [Customer Name] IS NULL OR LTRIM(RTRIM([Customer Name])) = '' THEN 1 ELSE 0 END) AS Blank_Customer_Name,
    SUM(CASE WHEN [Segment] IS NULL OR LTRIM(RTRIM([Segment])) = '' THEN 1 ELSE 0 END) AS Blank_Segment,
    SUM(CASE WHEN [Country/Region] IS NULL OR LTRIM(RTRIM([Country/Region])) = '' THEN 1 ELSE 0 END) AS Blank_Country,
    SUM(CASE WHEN [City] IS NULL OR LTRIM(RTRIM([City])) = '' THEN 1 ELSE 0 END) AS Blank_City,
    SUM(CASE WHEN [State/Province] IS NULL OR LTRIM(RTRIM([State/Province])) = '' THEN 1 ELSE 0 END) AS Blank_State,
    SUM(CASE WHEN [Region] IS NULL OR LTRIM(RTRIM([Region])) = '' THEN 1 ELSE 0 END) AS Blank_Region,
    SUM(CASE WHEN [Product ID] IS NULL OR LTRIM(RTRIM([Product ID])) = '' THEN 1 ELSE 0 END) AS Blank_Product_ID,
    SUM(CASE WHEN [Category] IS NULL OR LTRIM(RTRIM([Category])) = '' THEN 1 ELSE 0 END) AS Blank_Category,
    SUM(CASE WHEN [Sub-Category] IS NULL OR LTRIM(RTRIM([Sub-Category])) = '' THEN 1 ELSE 0 END) AS Blank_Sub_Category,
    SUM(CASE WHEN [Product Name] IS NULL OR LTRIM(RTRIM([Product Name])) = '' THEN 1 ELSE 0 END) AS Blank_Product_Name,
    SUM(CASE WHEN [Return Status] IS NULL OR LTRIM(RTRIM([Return Status])) = '' THEN 1 ELSE 0 END) AS Blank_Return_Status

FROM dbo.vw_Orders_Stage;

-- =====================================================
-- CATEGORICAL VALUE VALIDATION
-- =====================================================
-- Purpose: Review distinct values and frequencies
--          across key categorical columns.

SELECT
    'Ship Mode' AS Column_Name,
    [Ship Mode] AS Category_Value,
    COUNT(*) AS Record_Count
FROM dbo.vw_Orders_Stage
GROUP BY [Ship Mode]

UNION ALL

SELECT
    'Segment',
    [Segment],
    COUNT(*)
FROM dbo.vw_Orders_Stage
GROUP BY [Segment]

UNION ALL

SELECT
    'Region',
    [Region],
    COUNT(*)
FROM dbo.vw_Orders_Stage
GROUP BY [Region]

UNION ALL

SELECT
    'Category',
    [Category],
    COUNT(*)
FROM dbo.vw_Orders_Stage
GROUP BY [Category]

UNION ALL

SELECT
    'Return Status',
    [Return Status],
    COUNT(*)
FROM dbo.vw_Orders_Stage
GROUP BY [Return Status]

ORDER BY Column_Name, Category_Value;

-- LEADING AND TRAILING WHITESPACE VALIDATION
-- Purpose: Identify text values containing unwanted
--          spaces at the beginning or end.

SELECT
    'Order ID' AS Column_Name,
    COUNT(*) AS Affected_Rows
FROM dbo.vw_Orders_Stage
WHERE [Order ID] <> LTRIM(RTRIM([Order ID]))

UNION ALL

SELECT 'Ship Mode', COUNT(*)
FROM dbo.vw_Orders_Stage
WHERE [Ship Mode] <> LTRIM(RTRIM([Ship Mode]))

UNION ALL

SELECT 'Customer ID', COUNT(*)
FROM dbo.vw_Orders_Stage
WHERE [Customer ID] <> LTRIM(RTRIM([Customer ID]))

UNION ALL

SELECT 'Customer Name', COUNT(*)
FROM dbo.vw_Orders_Stage
WHERE [Customer Name] <> LTRIM(RTRIM([Customer Name]))

UNION ALL

SELECT 'Segment', COUNT(*)
FROM dbo.vw_Orders_Stage
WHERE [Segment] <> LTRIM(RTRIM([Segment]))

UNION ALL

SELECT 'Country/Region', COUNT(*)
FROM dbo.vw_Orders_Stage
WHERE [Country/Region] <> LTRIM(RTRIM([Country/Region]))

UNION ALL

SELECT 'City', COUNT(*)
FROM dbo.vw_Orders_Stage
WHERE [City] <> LTRIM(RTRIM([City]))

UNION ALL

SELECT 'State/Province', COUNT(*)
FROM dbo.vw_Orders_Stage
WHERE [State/Province] <> LTRIM(RTRIM([State/Province]))

UNION ALL

SELECT 'Region', COUNT(*)
FROM dbo.vw_Orders_Stage
WHERE [Region] <> LTRIM(RTRIM([Region]))

UNION ALL

SELECT 'Product ID', COUNT(*)
FROM dbo.vw_Orders_Stage
WHERE [Product ID] <> LTRIM(RTRIM([Product ID]))

UNION ALL

SELECT 'Category', COUNT(*)
FROM dbo.vw_Orders_Stage
WHERE [Category] <> LTRIM(RTRIM([Category]))

UNION ALL

SELECT 'Sub-Category', COUNT(*)
FROM dbo.vw_Orders_Stage
WHERE [Sub-Category] <> LTRIM(RTRIM([Sub-Category]))

UNION ALL

SELECT 'Product Name', COUNT(*)
FROM dbo.vw_Orders_Stage
WHERE [Product Name] <> LTRIM(RTRIM([Product Name]))

UNION ALL

SELECT 'Return Status', COUNT(*)
FROM dbo.vw_Orders_Stage
WHERE [Return Status] <> LTRIM(RTRIM([Return Status]));

-- CATEGORICAL CASE CONSISTENCY VALIDATION
-- Purpose: Identify categorical values that differ
--          only in letter casing.

SELECT
    'Ship Mode' AS Column_Name,
    LOWER([Ship Mode]) AS Normalized_Value,
    COUNT(DISTINCT [Ship Mode]) AS Case_Variations
FROM dbo.vw_Orders_Stage
GROUP BY LOWER([Ship Mode])
HAVING COUNT(DISTINCT [Ship Mode]) > 1

UNION ALL

SELECT
    'Segment',
    LOWER([Segment]),
    COUNT(DISTINCT [Segment])
FROM dbo.vw_Orders_Stage
GROUP BY LOWER([Segment])
HAVING COUNT(DISTINCT [Segment]) > 1

UNION ALL

SELECT
    'Region',
    LOWER([Region]),
    COUNT(DISTINCT [Region])
FROM dbo.vw_Orders_Stage
GROUP BY LOWER([Region])
HAVING COUNT(DISTINCT [Region]) > 1

UNION ALL

SELECT
    'Category',
    LOWER([Category]),
    COUNT(DISTINCT [Category])
FROM dbo.vw_Orders_Stage
GROUP BY LOWER([Category])
HAVING COUNT(DISTINCT [Category]) > 1

UNION ALL

SELECT
    'Return Status',
    LOWER([Return Status]),
    COUNT(DISTINCT [Return Status])
FROM dbo.vw_Orders_Stage
GROUP BY LOWER([Return Status])
HAVING COUNT(DISTINCT [Return Status]) > 1;

-- =====================================================
-- SPECIAL CHARACTER VALIDATION
-- =====================================================
-- Purpose: Identify tabs, carriage returns, and line
--          breaks in key text fields.

SELECT
    'Order ID' AS Column_Name,
    COUNT(*) AS Affected_Rows
FROM dbo.vw_Orders_Stage
WHERE [Order ID] LIKE '%' + CHAR(9) + '%'
   OR [Order ID] LIKE '%' + CHAR(10) + '%'
   OR [Order ID] LIKE '%' + CHAR(13) + '%'

UNION ALL

SELECT 'Customer ID', COUNT(*)
FROM dbo.vw_Orders_Stage
WHERE [Customer ID] LIKE '%' + CHAR(9) + '%'
   OR [Customer ID] LIKE '%' + CHAR(10) + '%'
   OR [Customer ID] LIKE '%' + CHAR(13) + '%'

UNION ALL

SELECT 'Customer Name', COUNT(*)
FROM dbo.vw_Orders_Stage
WHERE [Customer Name] LIKE '%' + CHAR(9) + '%'
   OR [Customer Name] LIKE '%' + CHAR(10) + '%'
   OR [Customer Name] LIKE '%' + CHAR(13) + '%'

UNION ALL

SELECT 'Product ID', COUNT(*)
FROM dbo.vw_Orders_Stage
WHERE [Product ID] LIKE '%' + CHAR(9) + '%'
   OR [Product ID] LIKE '%' + CHAR(10) + '%'
   OR [Product ID] LIKE '%' + CHAR(13) + '%'

UNION ALL

SELECT 'Product Name', COUNT(*)
FROM dbo.vw_Orders_Stage
WHERE [Product Name] LIKE '%' + CHAR(9) + '%'
   OR [Product Name] LIKE '%' + CHAR(10) + '%'
   OR [Product Name] LIKE '%' + CHAR(13) + '%'

UNION ALL

SELECT 'City', COUNT(*)
FROM dbo.vw_Orders_Stage
WHERE [City] LIKE '%' + CHAR(9) + '%'
   OR [City] LIKE '%' + CHAR(10) + '%'
   OR [City] LIKE '%' + CHAR(13) + '%'

UNION ALL

SELECT 'State/Province', COUNT(*)
FROM dbo.vw_Orders_Stage
WHERE [State/Province] LIKE '%' + CHAR(9) + '%'
   OR [State/Province] LIKE '%' + CHAR(10) + '%'
   OR [State/Province] LIKE '%' + CHAR(13) + '%';

-- =====================================================
-- NUMERIC PRECISION VALIDATION
-- =====================================================
-- Purpose: Examine decimal precision in Sales, Profit,
--          and Discount values.

SELECT
    'Sales' AS Column_Name,
    COUNT(*) AS Total_Rows,
    SUM(CASE
        WHEN [Sales] <> ROUND([Sales], 2) THEN 1
        ELSE 0
    END) AS More_Than_2_Decimal_Places,
    MAX(ABS([Sales] - ROUND([Sales], 2))) AS Maximum_Rounding_Difference
FROM dbo.vw_Orders_Stage

UNION ALL

SELECT
    'Profit',
    COUNT(*),
    SUM(CASE
        WHEN [Profit] <> ROUND([Profit], 2) THEN 1
        ELSE 0
    END),
    MAX(ABS([Profit] - ROUND([Profit], 2)))
FROM dbo.vw_Orders_Stage

UNION ALL

SELECT
    'Discount',
    COUNT(*),
    SUM(CASE
        WHEN [Discount] <> ROUND([Discount], 2) THEN 1
        ELSE 0
    END),
    MAX(ABS([Discount] - ROUND([Discount], 2)))
FROM dbo.vw_Orders_Stage;

-- HIGH-PRECISION SALES AND PROFIT INSPECTION
-- Purpose: Inspect sample records containing more than
--          two decimal places in Sales or Profit.

SELECT TOP 30
    [Row ID],
    [Order ID],
    [Product ID],
    [Sales],
    ROUND([Sales], 2) AS Rounded_Sales,
    [Profit],
    ROUND([Profit], 2) AS Rounded_Profit
FROM dbo.vw_Orders_Stage
WHERE [Sales] <> ROUND([Sales], 2)
   OR [Profit] <> ROUND([Profit], 2)
ORDER BY [Row ID];

-- =====================================================
-- FINANCIAL METRIC SUMMARY VALIDATION
-- =====================================================
-- Purpose: Review the range and aggregate values of
--          Sales, Profit, and Discount.

SELECT
    COUNT(*) AS Total_Records,

    MIN([Sales]) AS Minimum_Sales,
    MAX([Sales]) AS Maximum_Sales,
    SUM([Sales]) AS Total_Sales,
    AVG([Sales]) AS Average_Sales,

    MIN([Profit]) AS Minimum_Profit,
    MAX([Profit]) AS Maximum_Profit,
    SUM([Profit]) AS Total_Profit,
    AVG([Profit]) AS Average_Profit,

    MIN([Discount]) AS Minimum_Discount,
    MAX([Discount]) AS Maximum_Discount,
    AVG([Discount]) AS Average_Discount

FROM dbo.vw_Orders_Stage;

-- =====================================================
-- NEGATIVE PROFIT VALIDATION
-- =====================================================
-- Purpose: Identify loss-making transaction lines
--          and measure their financial impact.

SELECT
    COUNT(*) AS Total_Records,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    SUM(CASE
        WHEN [Profit] > 0 THEN 1
        ELSE 0
    END) AS Profitable_Rows,

    SUM(CASE
        WHEN [Profit] = 0 THEN 1
        ELSE 0
    END) AS Zero_Profit_Rows,

    SUM(CASE
        WHEN [Profit] < 0 THEN [Profit]
        ELSE 0
    END) AS Total_Loss,

    SUM(CASE
        WHEN [Profit] > 0 THEN [Profit]
        ELSE 0
    END) AS Total_Positive_Profit

FROM dbo.vw_Orders_Stage;

-- =====================================================
-- TOP LOSS-MAKING TRANSACTION INSPECTION
-- =====================================================
-- Purpose: Inspect the 20 transaction lines with
--          the highest financial losses.

SELECT TOP 20
    [Row ID],
    [Order ID],
    [Order Date],
    [Customer Name],
    [Product ID],
    [Product Name],
    [Category],
    [Sub-Category],
    [Sales],
    [Quantity],
    [Discount],
    [Profit]
FROM dbo.vw_Orders_Stage
WHERE [Profit] < 0
ORDER BY [Profit] ASC;

-- =====================================================
-- PROFITABILITY ANALYSIS BY DISCOUNT LEVEL
-- =====================================================
-- Purpose: Examine the relationship between discount
--          levels and loss-making transaction lines.

SELECT
    CASE
        WHEN [Discount] = 0 THEN '0% Discount'
        WHEN [Discount] <= 0.2 THEN '1-20% Discount'
        WHEN [Discount] <= 0.4 THEN '21-40% Discount'
        WHEN [Discount] <= 0.6 THEN '41-60% Discount'
        ELSE '61-80% Discount'
    END AS Discount_Band,

    COUNT(*) AS Total_Transaction_Rows,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    SUM(CASE
        WHEN [Profit] > 0 THEN 1
        ELSE 0
    END) AS Profitable_Rows,

    SUM(CASE
        WHEN [Profit] < 0 THEN [Profit]
        ELSE 0
    END) AS Total_Loss,

    SUM([Profit]) AS Net_Profit

FROM dbo.vw_Orders_Stage
GROUP BY
    CASE
        WHEN [Discount] = 0 THEN '0% Discount'
        WHEN [Discount] <= 0.2 THEN '1-20% Discount'
        WHEN [Discount] <= 0.4 THEN '21-40% Discount'
        WHEN [Discount] <= 0.6 THEN '41-60% Discount'
        ELSE '61-80% Discount'
    END
ORDER BY
    MIN([Discount]);

-- =====================================================
-- CATEGORY-LEVEL PROFITABILITY ANALYSIS
-- =====================================================
-- Purpose: Compare sales, profit, and loss-making
--          transaction lines across product categories.

SELECT
    [Category],

    COUNT(*) AS Total_Transaction_Rows,

    SUM([Sales]) AS Total_Sales,

    SUM([Profit]) AS Net_Profit,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    SUM(CASE
        WHEN [Profit] < 0 THEN [Profit]
        ELSE 0
    END) AS Total_Loss,

    CAST(
        SUM([Profit]) * 100.0 / NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage

FROM dbo.vw_Orders_Stage
GROUP BY [Category]
ORDER BY Net_Profit DESC;

-- =====================================================
-- SUB-CATEGORY PROFITABILITY ANALYSIS
-- =====================================================
-- Purpose: Identify high-performing and loss-making
--          product sub-categories.

SELECT
    [Category],
    [Sub-Category],

    COUNT(*) AS Total_Transaction_Rows,

    SUM([Sales]) AS Total_Sales,

    SUM([Profit]) AS Net_Profit,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    SUM(CASE
        WHEN [Profit] < 0 THEN [Profit]
        ELSE 0
    END) AS Total_Loss,

    CAST(
        SUM([Profit]) * 100.0 / NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage

FROM dbo.vw_Orders_Stage
GROUP BY
    [Category],
    [Sub-Category]
ORDER BY
    Net_Profit ASC;

-- =====================================================
-- DISCOUNT IMPACT BY SUB-CATEGORY
-- =====================================================
-- Purpose: Examine average discounts, loss-making
--          transactions, and profitability by
--          product sub-category.

SELECT
    [Category],
    [Sub-Category],

    COUNT(*) AS Total_Transaction_Rows,

    CAST(AVG([Discount]) * 100 AS DECIMAL(10, 2))
        AS Average_Discount_Percentage,

    SUM(CASE
        WHEN [Discount] > 0.4 THEN 1
        ELSE 0
    END) AS High_Discount_Rows,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    SUM([Profit]) AS Net_Profit,

    CAST(
        SUM([Profit]) * 100.0 / NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage

FROM dbo.vw_Orders_Stage
GROUP BY
    [Category],
    [Sub-Category]
ORDER BY
    Average_Discount_Percentage DESC;

-- =====================================================
-- REGIONAL SALES AND PROFITABILITY ANALYSIS
-- =====================================================
-- Purpose: Compare sales, profit, profit margins,
--          order volume, and loss-making transactions
--          across geographical regions.

SELECT
    [Region],

    COUNT(*) AS Total_Transaction_Rows,

    COUNT(DISTINCT [Order ID]) AS Total_Orders,

    COUNT(DISTINCT [Customer ID]) AS Unique_Customers,

    SUM([Sales]) AS Total_Sales,

    SUM([Profit]) AS Net_Profit,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows

FROM dbo.vw_Orders_Stage
GROUP BY
    [Region]
ORDER BY
    Net_Profit DESC;

-- =====================================================
-- REGIONAL DISCOUNT AND PROFITABILITY ANALYSIS
-- =====================================================
-- Purpose: Compare average discount levels and
--          loss-making transactions across regions.

SELECT
    [Region],

    COUNT(*) AS Total_Transaction_Rows,

    CAST(
        AVG([Discount]) * 100
        AS DECIMAL(10, 2)
    ) AS Average_Discount_Percentage,

    SUM(CASE
        WHEN [Discount] > 0.4 THEN 1
        ELSE 0
    END) AS High_Discount_Rows,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    SUM([Profit]) AS Net_Profit,

    CAST(
        SUM([Profit]) * 100.0 / NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage

FROM dbo.vw_Orders_Stage

GROUP BY
    [Region]

ORDER BY
    Average_Discount_Percentage DESC;

-- =====================================================
-- REGIONAL CATEGORY PERFORMANCE ANALYSIS
-- =====================================================
-- Purpose: Compare sales, profitability, and
--          loss-making transactions by region
--          and product category.

SELECT
    [Region],
    [Category],

    COUNT(*) AS Total_Transaction_Rows,

    SUM([Sales]) AS Total_Sales,

    SUM([Profit]) AS Net_Profit,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    CAST(
        AVG([Discount]) * 100
        AS DECIMAL(10, 2)
    ) AS Average_Discount_Percentage

FROM dbo.vw_Orders_Stage

GROUP BY
    [Region],
    [Category]

ORDER BY
    [Region],
    [Category];

-- =====================================================
-- CENTRAL REGION SUB-CATEGORY PROFITABILITY
-- =====================================================
-- Purpose: Identify sub-categories contributing
--          to weak profitability in the Central region.

SELECT
    [Category],
    [Sub-Category],

    COUNT(*) AS Total_Transaction_Rows,

    SUM([Sales]) AS Total_Sales,

    SUM([Profit]) AS Net_Profit,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    CAST(
        AVG([Discount]) * 100
        AS DECIMAL(10, 2)
    ) AS Average_Discount_Percentage

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'Central'

GROUP BY
    [Category],
    [Sub-Category]

ORDER BY
    Net_Profit ASC;

-- =====================================================
-- REGIONAL COMPARISON OF CENTRAL LOSS-MAKING
-- SUB-CATEGORIES
-- =====================================================
-- Purpose: Compare discount levels and profitability
--          of Central's key loss-making sub-categories
--          across all four regions.

SELECT
    [Region],
    [Category],
    [Sub-Category],

    COUNT(*) AS Total_Transaction_Rows,

    SUM([Sales]) AS Total_Sales,

    SUM([Profit]) AS Net_Profit,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage,

    CAST(
        AVG([Discount]) * 100
        AS DECIMAL(10, 2)
    ) AS Average_Discount_Percentage,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows

FROM dbo.vw_Orders_Stage

WHERE [Sub-Category] IN (
    'Furnishings',
    'Tables',
    'Appliances',
    'Bookcases',
    'Machines',
    'Binders',
    'Supplies'
)

GROUP BY
    [Region],
    [Category],
    [Sub-Category]

ORDER BY
    [Sub-Category],
    [Region];

-- =====================================================
-- CENTRAL REGION DISCOUNT-BAND PROFITABILITY
-- =====================================================
-- Purpose: Examine profitability across discount
--          bands for Central's key problem
--          sub-categories.

SELECT
    [Sub-Category],

    CASE
        WHEN [Discount] = 0 THEN '0%'
        WHEN [Discount] <= 0.2 THEN '1-20%'
        WHEN [Discount] <= 0.4 THEN '21-40%'
        WHEN [Discount] <= 0.6 THEN '41-60%'
        ELSE '61-80%'
    END AS Discount_Band,

    COUNT(*) AS Total_Transaction_Rows,

    SUM([Sales]) AS Total_Sales,

    SUM([Profit]) AS Net_Profit,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'Central'
  AND [Sub-Category] IN (
      'Appliances',
      'Binders',
      'Furnishings'
  )

GROUP BY
    [Sub-Category],
    CASE
        WHEN [Discount] = 0 THEN '0%'
        WHEN [Discount] <= 0.2 THEN '1-20%'
        WHEN [Discount] <= 0.4 THEN '21-40%'
        WHEN [Discount] <= 0.6 THEN '41-60%'
        ELSE '61-80%'
    END

ORDER BY
    [Sub-Category],
    Discount_Band;

-- =====================================================
-- CENTRAL REGION HIGH-DISCOUNT LOSS INSPECTION
-- =====================================================
-- Purpose: Identify products and transactions
--          responsible for losses in high-discount
--          Appliances, Binders, and Furnishings.

SELECT TOP 30
    [Sub-Category],
    [Product Name],
    [Order ID],
    [Order Date],
    [Sales],
    [Quantity],
    [Discount],
    [Profit]

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'Central'
  AND [Sub-Category] IN (
      'Appliances',
      'Binders',
      'Furnishings'
  )
  AND [Discount] > 0.4
  AND [Profit] < 0

ORDER BY
    [Profit] ASC;

-- =====================================================
-- CENTRAL REGION PRODUCT-LEVEL LOSS ANALYSIS
-- =====================================================
-- Purpose: Rank products by cumulative losses and
--          identify products with recurring
--          high-discount loss-making transactions.

SELECT
    [Category],
    [Sub-Category],
    [Product Name],

    COUNT(*) AS Loss_Making_Transaction_Rows,

    SUM([Quantity]) AS Total_Quantity,

    SUM([Sales]) AS Total_Sales,

    SUM([Profit]) AS Total_Loss,

    CAST(
        AVG([Discount]) * 100
        AS DECIMAL(10, 2)
    ) AS Average_Discount_Percentage,

    MAX([Discount]) * 100 AS Maximum_Discount_Percentage

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'Central'
  AND [Sub-Category] IN (
      'Appliances',
      'Binders',
      'Furnishings'
  )
  AND [Profit] < 0

GROUP BY
    [Category],
    [Sub-Category],
    [Product Name]

ORDER BY
    Total_Loss ASC;

-- =====================================================
-- CENTRAL REGION SUB-CATEGORY LOSS CONTRIBUTION
-- =====================================================
-- Purpose: Measure each sub-category's contribution
--          to Central region losses and net profit.

SELECT
    [Sub-Category],

    COUNT(*) AS Total_Transaction_Rows,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    CAST(
        SUM(CASE
            WHEN [Profit] < 0 THEN [Profit]
            ELSE 0
        END)
        AS DECIMAL(18, 2)
    ) AS Total_Loss,

    CAST(
        SUM([Profit])
        AS DECIMAL(18, 2)
    ) AS Net_Profit,

    CAST(
        SUM([Sales])
        AS DECIMAL(18, 2)
    ) AS Total_Sales,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'Central'

GROUP BY
    [Sub-Category]

ORDER BY
    Net_Profit ASC;

-- =====================================================
-- CENTRAL REGION PRODUCT-LEVEL NET PROFITABILITY
-- =====================================================
-- Purpose: Identify products with negative overall
--          profitability after including all transactions.

SELECT
    [Category],
    [Sub-Category],
    [Product ID],
    [Product Name],

    COUNT(*) AS Total_Transaction_Rows,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    CAST(
        SUM([Sales])
        AS DECIMAL(18, 2)
    ) AS Total_Sales,

    CAST(
        SUM([Profit])
        AS DECIMAL(18, 2)
    ) AS Net_Profit,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage,

    CAST(
        AVG([Discount]) * 100
        AS DECIMAL(10, 2)
    ) AS Average_Discount_Percentage

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'Central'
  AND [Sub-Category] IN (
      'Furnishings',
      'Tables',
      'Appliances',
      'Bookcases',
      'Machines',
      'Binders',
      'Supplies'
  )

GROUP BY
    [Category],
    [Sub-Category],
    [Product ID],
    [Product Name]

HAVING ROUND(SUM([Profit]), 2) < 0

ORDER BY
    Net_Profit ASC;

-- =====================================================
-- CENTRAL REGION PRODUCT-LEVEL DISCOUNT VALIDATION
-- =====================================================
-- Purpose: Verify product-level average discount
--          values against the validated discount range.

SELECT
    [Sub-Category],
    [Product ID],
    [Product Name],

    COUNT(*) AS Total_Transaction_Rows,

    CAST(
        MIN([Discount])
        AS DECIMAL(10, 4)
    ) AS Minimum_Discount,

    CAST(
        AVG([Discount])
        AS DECIMAL(10, 4)
    ) AS Average_Discount,

    CAST(
        MAX([Discount])
        AS DECIMAL(10, 4)
    ) AS Maximum_Discount

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'Central'
  AND [Sub-Category] IN (
      'Furnishings',
      'Tables',
      'Appliances',
      'Bookcases',
      'Machines',
      'Binders',
      'Supplies'
  )

GROUP BY
    [Sub-Category],
    [Product ID],
    [Product Name]

HAVING SUM([Profit]) < 0

ORDER BY
    [Sub-Category],
    Average_Discount DESC;

-- =====================================================
-- CENTRAL REGION NEAR-ZERO PRODUCT PROFIT VALIDATION
-- =====================================================
-- Purpose: Identify products with negative net profit
--          that rounds to 0.00 in the displayed output.

SELECT
    [Product ID],
    [Product Name],

    SUM([Profit]) AS Exact_Net_Profit,

    CAST(
        SUM([Profit])
        AS DECIMAL(18, 2)
    ) AS Rounded_Net_Profit

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'Central'
  AND [Product ID] = 'OFF-BI-10002225'

GROUP BY
    [Product ID],
    [Product Name]

HAVING SUM([Profit]) < 0;

-- =====================================================
-- CENTRAL REGION SUB-CATEGORY LOSS CONTRIBUTION %
-- =====================================================
-- Purpose: Calculate each loss-making sub-category's
--          contribution to combined negative net profit.

WITH SubCategoryProfit AS
(
    SELECT
        [Sub-Category],
        SUM([Profit]) AS Net_Profit
    FROM dbo.vw_Orders_Stage
    WHERE [Region] = 'Central'
    GROUP BY [Sub-Category]
),
LossMakingCategories AS
(
    SELECT *
    FROM SubCategoryProfit
    WHERE ROUND(Net_Profit, 2) < 0
)
SELECT
    [Sub-Category],

    CAST(
        Net_Profit AS DECIMAL(18, 2)
    ) AS Net_Profit,

    CAST(
        ABS(Net_Profit) * 100.0 /
        SUM(ABS(Net_Profit)) OVER ()
        AS DECIMAL(10, 2)
    ) AS Loss_Contribution_Percentage

FROM LossMakingCategories
ORDER BY Net_Profit ASC;

-- =====================================================
-- CENTRAL REGION FURNISHINGS PRODUCT-LEVEL ANALYSIS
-- =====================================================
-- Purpose: Identify Furnishings products with negative
--          overall net profitability in Central region.

SELECT
    [Product ID],
    [Product Name],

    COUNT(*) AS Total_Transaction_Rows,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    CAST(
        SUM(CASE
            WHEN [Profit] < 0 THEN [Profit]
            ELSE 0
        END)
        AS DECIMAL(18, 2)
    ) AS Total_Loss,

    CAST(
        SUM([Sales])
        AS DECIMAL(18, 2)
    ) AS Total_Sales,

    CAST(
        SUM([Profit])
        AS DECIMAL(18, 2)
    ) AS Net_Profit,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage,

    CAST(
        AVG([Discount]) * 100
        AS DECIMAL(10, 2)
    ) AS Average_Discount_Percentage

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'Central'
  AND [Sub-Category] = 'Furnishings'

GROUP BY
    [Product ID],
    [Product Name]

HAVING ROUND(SUM([Profit]), 2) < 0

ORDER BY
    Net_Profit ASC;

-- =====================================================
-- CENTRAL FURNISHINGS TOP LOSS PRODUCT INSPECTION
-- =====================================================
-- Purpose: Inspect transaction-level details for the
--          five most loss-making Furnishings products.

SELECT
    [Order ID],
    [Order Date],
    [Product ID],
    [Product Name],
    [Quantity],
    [Sales],
    [Discount],
    [Profit]

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'Central'
  AND [Sub-Category] = 'Furnishings'
  AND [Product ID] IN (
      'FUR-FU-10003806',
      'FUR-FU-10001468',
      'FUR-FU-10003601',
      'FUR-FU-10000576',
      'FUR-FU-10002918'
  )

ORDER BY
    [Profit] ASC;

-- =====================================================
-- CENTRAL FURNISHINGS DISCOUNT-BAND ANALYSIS
-- =====================================================
-- Purpose: Measure transaction profitability across
--          discount bands in Central Furnishings.

SELECT
    CASE
        WHEN [Discount] = 0 THEN '0%'
        WHEN [Discount] <= 0.20 THEN '1-20%'
        WHEN [Discount] <= 0.40 THEN '21-40%'
        WHEN [Discount] <= 0.60 THEN '41-60%'
        ELSE '61-80%'
    END AS Discount_Band,

    COUNT(*) AS Total_Transaction_Rows,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    CAST(
        SUM([Profit])
        AS DECIMAL(18, 2)
    ) AS Net_Profit,

    CAST(
        SUM([Sales])
        AS DECIMAL(18, 2)
    ) AS Total_Sales,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'Central'
  AND [Sub-Category] = 'Furnishings'

GROUP BY
    CASE
        WHEN [Discount] = 0 THEN '0%'
        WHEN [Discount] <= 0.20 THEN '1-20%'
        WHEN [Discount] <= 0.40 THEN '21-40%'
        WHEN [Discount] <= 0.60 THEN '41-60%'
        ELSE '61-80%'
    END

ORDER BY
    MIN([Discount]);

    
-- =====================================================
-- CENTRAL REGION TABLES PRODUCT-LEVEL ANALYSIS
-- =====================================================
-- Purpose: Identify Tables products with negative
--          overall net profitability in Central region.

SELECT
    [Product ID],
    [Product Name],

    COUNT(*) AS Total_Transaction_Rows,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    CAST(
        SUM(CASE
            WHEN [Profit] < 0 THEN [Profit]
            ELSE 0
        END)
        AS DECIMAL(18, 2)
    ) AS Total_Loss,

    CAST(
        SUM([Sales])
        AS DECIMAL(18, 2)
    ) AS Total_Sales,

    CAST(
        SUM([Profit])
        AS DECIMAL(18, 2)
    ) AS Net_Profit,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage,

    CAST(
        AVG([Discount]) * 100
        AS DECIMAL(10, 2)
    ) AS Average_Discount_Percentage

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'Central'
  AND [Sub-Category] = 'Tables'

GROUP BY
    [Product ID],
    [Product Name]

HAVING ROUND(SUM([Profit]), 2) < 0

ORDER BY
    Net_Profit ASC;

-- =====================================================
-- CENTRAL TABLES TOP LOSS PRODUCT INSPECTION
-- =====================================================
-- Purpose: Inspect transaction-level details for the
--          five most loss-making Tables products.

SELECT
    [Order ID],
    [Order Date],
    [Product ID],
    [Product Name],
    [Quantity],
    [Sales],
    [Discount],
    [Profit]

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'Central'
  AND [Sub-Category] = 'Tables'
  AND [Product ID] IN (
      'FUR-TA-10002958',
      'FUR-TA-10004289',
      'FUR-TA-10004256',
      'FUR-TA-10002645',
      'FUR-TA-10004534'
  )

ORDER BY
    [Profit] ASC;

-- =====================================================
-- CENTRAL TABLES DISCOUNT-BAND ANALYSIS
-- =====================================================
-- Purpose: Measure transaction profitability across
--          discount bands in Central Tables.

SELECT
    CASE
        WHEN [Discount] = 0 THEN '0%'
        WHEN [Discount] <= 0.20 THEN '1-20%'
        WHEN [Discount] <= 0.40 THEN '21-40%'
        WHEN [Discount] <= 0.60 THEN '41-60%'
        ELSE '61-80%'
    END AS Discount_Band,

    COUNT(*) AS Total_Transaction_Rows,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    CAST(
        SUM([Profit])
        AS DECIMAL(18, 2)
    ) AS Net_Profit,

    CAST(
        SUM([Sales])
        AS DECIMAL(18, 2)
    ) AS Total_Sales,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'Central'
  AND [Sub-Category] = 'Tables'

GROUP BY
    CASE
        WHEN [Discount] = 0 THEN '0%'
        WHEN [Discount] <= 0.20 THEN '1-20%'
        WHEN [Discount] <= 0.40 THEN '21-40%'
        WHEN [Discount] <= 0.60 THEN '41-60%'
        ELSE '61-80%'
    END

ORDER BY
    MIN([Discount]);

-- CENTRAL APPLIANCES TOP LOSS-MAKING PRODUCT INSPECTION
-- Purpose: Inspect individual transactions for the five
--          most unprofitable Appliances products.

SELECT
    [Order ID],
    [Order Date],
    [Product ID],
    [Product Name],
    [Quantity],
    [Sales],
    [Discount],
    [Profit]

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'Central'
  AND [Sub-Category] = 'Appliances'
  AND [Product ID] IN (
      'OFF-AP-10002534',
      'OFF-AP-10002651',
      'OFF-AP-10000828',
      'OFF-AP-10002518',
      'OFF-AP-10000390'
  )

ORDER BY
    [Product ID],
    [Order Date];

-- CENTRAL APPLIANCES DISCOUNT-BAND ANALYSIS
-- Purpose: Measure transaction profitability across
--          discount bands in Central Appliances.

SELECT
    CASE
        WHEN [Discount] = 0 THEN '0%'
        WHEN [Discount] <= 0.20 THEN '1-20%'
        WHEN [Discount] <= 0.40 THEN '21-40%'
        WHEN [Discount] <= 0.60 THEN '41-60%'
        ELSE '61-80%'
    END AS Discount_Band,

    COUNT(*) AS Total_Transaction_Rows,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    CAST(
        SUM([Profit])
        AS DECIMAL(18, 2)
    ) AS Net_Profit,

    CAST(
        SUM([Sales])
        AS DECIMAL(18, 2)
    ) AS Total_Sales,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'Central'
  AND [Sub-Category] = 'Appliances'

GROUP BY
    CASE
        WHEN [Discount] = 0 THEN '0%'
        WHEN [Discount] <= 0.20 THEN '1-20%'
        WHEN [Discount] <= 0.40 THEN '21-40%'
        WHEN [Discount] <= 0.60 THEN '41-60%'
        ELSE '61-80%'
    END

ORDER BY
    MIN([Discount]);

-- CENTRAL REGION BOOKCASES PRODUCT-LEVEL ANALYSIS
-- Purpose: Identify Bookcases products with negative
--          overall net profitability in Central region.

SELECT
    [Product ID],
    [Product Name],

    COUNT(*) AS Total_Transaction_Rows,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    CAST(
        SUM(CASE
            WHEN [Profit] < 0 THEN [Profit]
            ELSE 0
        END)
        AS DECIMAL(18, 2)
    ) AS Total_Loss,

    CAST(
        SUM([Sales])
        AS DECIMAL(18, 2)
    ) AS Total_Sales,

    CAST(
        SUM([Profit])
        AS DECIMAL(18, 2)
    ) AS Net_Profit,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage,

    CAST(
        AVG([Discount]) * 100
        AS DECIMAL(10, 2)
    ) AS Average_Discount_Percentage

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'Central'
  AND [Sub-Category] = 'Bookcases'

GROUP BY
    [Product ID],
    [Product Name]

HAVING ROUND(SUM([Profit]), 2) < 0

ORDER BY
    Net_Profit ASC;

-- CENTRAL BOOKCASES TOP LOSS-MAKING PRODUCT INSPECTION
-- Purpose: Inspect individual transactions for the five
--          most unprofitable Bookcases products.

SELECT
    [Order ID],
    [Order Date],
    [Product ID],
    [Product Name],
    [Quantity],
    [Sales],
    [Discount],
    [Profit]

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'Central'
  AND [Sub-Category] = 'Bookcases'
  AND [Product ID] IN (
      'FUR-BO-10000780',
      'FUR-BO-10003272',
      'FUR-BO-10004834',
      'FUR-BO-10003965',
      'FUR-BO-10004218'
  )

ORDER BY
    [Product ID],
    [Order Date];

-- CENTRAL BOOKCASES DISCOUNT-BAND ANALYSIS
-- Purpose: Measure transaction profitability across
--          discount bands in Central Bookcases.

SELECT
    CASE
        WHEN [Discount] = 0 THEN '0%'
        WHEN [Discount] <= 0.20 THEN '1-20%'
        WHEN [Discount] <= 0.40 THEN '21-40%'
        WHEN [Discount] <= 0.60 THEN '41-60%'
        ELSE '61-80%'
    END AS Discount_Band,

    COUNT(*) AS Total_Transaction_Rows,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    CAST(
        SUM([Profit])
        AS DECIMAL(18, 2)
    ) AS Net_Profit,

    CAST(
        SUM([Sales])
        AS DECIMAL(18, 2)
    ) AS Total_Sales,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'Central'
  AND [Sub-Category] = 'Bookcases'

GROUP BY
    CASE
        WHEN [Discount] = 0 THEN '0%'
        WHEN [Discount] <= 0.20 THEN '1-20%'
        WHEN [Discount] <= 0.40 THEN '21-40%'
        WHEN [Discount] <= 0.60 THEN '41-60%'
        ELSE '61-80%'
    END

ORDER BY
    MIN([Discount]);

-- CENTRAL REGION MACHINES PRODUCT-LEVEL ANALYSIS
-- Purpose: Identify Machines products with negative
--          overall net profitability in Central region.

SELECT
    [Product ID],
    [Product Name],

    COUNT(*) AS Total_Transaction_Rows,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    CAST(
        SUM(CASE
            WHEN [Profit] < 0 THEN [Profit]
            ELSE 0
        END)
        AS DECIMAL(18, 2)
    ) AS Total_Loss,

    CAST(
        SUM([Sales])
        AS DECIMAL(18, 2)
    ) AS Total_Sales,

    CAST(
        SUM([Profit])
        AS DECIMAL(18, 2)
    ) AS Net_Profit,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage,

    CAST(
        AVG([Discount]) * 100
        AS DECIMAL(10, 2)
    ) AS Average_Discount_Percentage

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'Central'
  AND [Sub-Category] = 'Machines'

GROUP BY
    [Product ID],
    [Product Name]

HAVING ROUND(SUM([Profit]), 2) < 0

ORDER BY
    Net_Profit ASC;

-- CENTRAL MACHINES LOSS-MAKING PRODUCT INSPECTION
-- Purpose: Inspect individual transactions for the
--          seven loss-making Machines products.

SELECT
    [Order ID],
    [Order Date],
    [Product ID],
    [Product Name],
    [Quantity],
    [Sales],
    [Discount],
    [Profit]

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'Central'
  AND [Sub-Category] = 'Machines'
  AND [Product ID] IN (
      'TEC-MA-10000822',
      'TEC-MA-10004679',
      'TEC-MA-10000488',
      'TEC-MA-10003353',
      'TEC-MA-10002210',
      'TEC-MA-10001972',
      'TEC-MA-10003230'
  )

ORDER BY
    [Product ID],
    [Order Date];

-- CENTRAL MACHINES DISCOUNT-BAND ANALYSIS
-- Purpose: Measure transaction profitability across
--          discount bands in Central Machines.

SELECT
    CASE
        WHEN [Discount] = 0 THEN '0%'
        WHEN [Discount] <= 0.20 THEN '1-20%'
        WHEN [Discount] <= 0.40 THEN '21-40%'
        WHEN [Discount] <= 0.60 THEN '41-60%'
        ELSE '61-80%'
    END AS Discount_Band,

    COUNT(*) AS Total_Transaction_Rows,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    CAST(
        SUM([Profit])
        AS DECIMAL(18, 2)
    ) AS Net_Profit,

    CAST(
        SUM([Sales])
        AS DECIMAL(18, 2)
    ) AS Total_Sales,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'Central'
  AND [Sub-Category] = 'Machines'

GROUP BY
    CASE
        WHEN [Discount] = 0 THEN '0%'
        WHEN [Discount] <= 0.20 THEN '1-20%'
        WHEN [Discount] <= 0.40 THEN '21-40%'
        WHEN [Discount] <= 0.60 THEN '41-60%'
        ELSE '61-80%'
    END

ORDER BY
    MIN([Discount]);

-- CENTRAL REGION SUPPLIES PRODUCT-LEVEL ANALYSIS
-- Purpose: Identify Supplies products with negative
--          overall net profitability in Central region.

SELECT
    [Product ID],
    [Product Name],

    COUNT(*) AS Total_Transaction_Rows,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    CAST(
        SUM(CASE
            WHEN [Profit] < 0 THEN [Profit]
            ELSE 0
        END)
        AS DECIMAL(18, 2)
    ) AS Total_Loss,

    CAST(
        SUM([Sales])
        AS DECIMAL(18, 2)
    ) AS Total_Sales,

    CAST(
        SUM([Profit])
        AS DECIMAL(18, 2)
    ) AS Net_Profit,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage,

    CAST(
        AVG([Discount]) * 100
        AS DECIMAL(10, 2)
    ) AS Average_Discount_Percentage

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'Central'
  AND [Sub-Category] = 'Supplies'

GROUP BY
    [Product ID],
    [Product Name]

HAVING ROUND(SUM([Profit]), 2) < 0

ORDER BY
    Net_Profit ASC;

-- CENTRAL SUPPLIES LOSS-MAKING PRODUCT INSPECTION
-- Purpose: Inspect individual transactions for the
--          seven loss-making Supplies products.

SELECT
    [Order ID],
    [Order Date],
    [Product ID],
    [Product Name],
    [Quantity],
    [Sales],
    [Discount],
    [Profit]

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'Central'
  AND [Sub-Category] = 'Supplies'
  AND [Product ID] IN (
      'OFF-SU-10000151',
      'OFF-SU-10003505',
      'OFF-SU-10003567',
      'OFF-SU-10004498',
      'OFF-SU-10000432',
      'OFF-SU-10001935',
      'OFF-SU-10001225'
  )

ORDER BY
    [Product ID],
    [Order Date];

-- CENTRAL SUPPLIES DISCOUNT-BAND ANALYSIS
-- Purpose: Measure transaction profitability across
--          discount bands in Central Supplies.

SELECT
    CASE
        WHEN [Discount] = 0 THEN '0%'
        WHEN [Discount] <= 0.20 THEN '1-20%'
        WHEN [Discount] <= 0.40 THEN '21-40%'
        WHEN [Discount] <= 0.60 THEN '41-60%'
        ELSE '61-80%'
    END AS Discount_Band,

    COUNT(*) AS Total_Transaction_Rows,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    CAST(
        SUM([Profit])
        AS DECIMAL(18, 2)
    ) AS Net_Profit,

    CAST(
        SUM([Sales])
        AS DECIMAL(18, 2)
    ) AS Total_Sales,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'Central'
  AND [Sub-Category] = 'Supplies'

GROUP BY
    CASE
        WHEN [Discount] = 0 THEN '0%'
        WHEN [Discount] <= 0.20 THEN '1-20%'
        WHEN [Discount] <= 0.40 THEN '21-40%'
        WHEN [Discount] <= 0.60 THEN '41-60%'
        ELSE '61-80%'
    END

ORDER BY
    MIN([Discount]);

-- CENTRAL REGION CONSOLIDATED SUB-CATEGORY PERFORMANCE
-- Purpose: Consolidate profitability and discount metrics
--          for all seven negative-net-profit sub-categories.

SELECT
    [Sub-Category],

    COUNT(*) AS Total_Transaction_Rows,

    COUNT(DISTINCT [Order ID]) AS Total_Orders,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    CAST(SUM([Sales]) AS DECIMAL(18, 2)) AS Total_Sales,

    CAST(SUM([Profit]) AS DECIMAL(18, 2)) AS Net_Profit,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage,

    CAST(
        AVG([Discount]) * 100.0
        AS DECIMAL(10, 2)
    ) AS Average_Discount_Percentage

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'Central'
  AND [Sub-Category] IN (
      'Furnishings',
      'Tables',
      'Appliances',
      'Bookcases',
      'Machines',
      'Binders',
      'Supplies'
  )

GROUP BY
    [Sub-Category]

ORDER BY
    SUM([Profit]) ASC;

-- EAST REGION SUB-CATEGORY PROFITABILITY ANALYSIS
-- Purpose: Identify profitable and loss-making
--          sub-categories within the East region.

SELECT
    [Category],
    [Sub-Category],

    COUNT(*) AS Total_Transaction_Rows,

    COUNT(DISTINCT [Order ID]) AS Total_Orders,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    CAST(SUM([Sales]) AS DECIMAL(18, 2)) AS Total_Sales,

    CAST(SUM([Profit]) AS DECIMAL(18, 2)) AS Net_Profit,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage,

    CAST(
        AVG([Discount]) * 100.0
        AS DECIMAL(10, 2)
    ) AS Average_Discount_Percentage

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'East'

GROUP BY
    [Category],
    [Sub-Category]

ORDER BY
    SUM([Profit]) ASC;

-- EAST REGION TABLES PRODUCT-LEVEL LOSS ANALYSIS
-- Purpose: Identify products with negative combined
--          net profit in the East region.

SELECT
    [Product ID],
    [Product Name],

    COUNT(*) AS Total_Transaction_Rows,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    CAST(
        SUM(CASE
            WHEN [Profit] < 0 THEN [Profit]
            ELSE 0
        END)
        AS DECIMAL(18, 2)
    ) AS Total_Loss,

    CAST(SUM([Sales]) AS DECIMAL(18, 2)) AS Total_Sales,

    CAST(SUM([Profit]) AS DECIMAL(18, 2)) AS Net_Profit,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage,

    CAST(
        AVG([Discount]) * 100.0
        AS DECIMAL(10, 2)
    ) AS Average_Discount_Percentage

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'East'
  AND [Sub-Category] = 'Tables'

GROUP BY
    [Product ID],
    [Product Name]

HAVING ROUND(SUM([Profit]), 2) < 0

ORDER BY
    SUM([Profit]) ASC;

-- EAST TABLES TOP LOSS-MAKING PRODUCT INSPECTION
-- Purpose: Inspect individual transactions for the
--          five products with the largest net losses.

SELECT
    [Order ID],
    [Order Date],
    [Product ID],
    [Product Name],
    [Quantity],
    [Sales],
    [Discount],
    [Profit]

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'East'
  AND [Sub-Category] = 'Tables'
  AND [Product ID] IN (
      'FUR-TA-10004154',
      'FUR-TA-10003238',
      'FUR-TA-10003954',
      'FUR-TA-10002958',
      'FUR-TA-10003473'
  )

ORDER BY
    [Product ID],
    [Order Date];

-- EAST TABLES DISCOUNT-BAND PROFITABILITY ANALYSIS
-- Purpose: Measure profitability across discount bands
--          for East Region Tables transactions.

SELECT
    CASE
        WHEN [Discount] = 0 THEN '0%'
        WHEN [Discount] <= 0.20 THEN '1-20%'
        WHEN [Discount] <= 0.40 THEN '21-40%'
        WHEN [Discount] <= 0.60 THEN '41-60%'
        ELSE '61-80%'
    END AS Discount_Band,

    COUNT(*) AS Total_Transaction_Rows,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    CAST(
        SUM([Profit]) AS DECIMAL(18, 2)
    ) AS Net_Profit,

    CAST(
        SUM([Sales]) AS DECIMAL(18, 2)
    ) AS Total_Sales,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'East'
  AND [Sub-Category] = 'Tables'

GROUP BY
    CASE
        WHEN [Discount] = 0 THEN '0%'
        WHEN [Discount] <= 0.20 THEN '1-20%'
        WHEN [Discount] <= 0.40 THEN '21-40%'
        WHEN [Discount] <= 0.60 THEN '41-60%'
        ELSE '61-80%'
    END

ORDER BY
    MIN([Discount]);

-- EAST REGION BOOKCASES PRODUCT-LEVEL LOSS ANALYSIS
-- Purpose: Identify products with negative combined
--          net profit in East Region Bookcases.

SELECT
    [Product ID],
    [Product Name],

    COUNT(*) AS Total_Transaction_Rows,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    CAST(
        SUM(CASE
            WHEN [Profit] < 0 THEN [Profit]
            ELSE 0
        END)
        AS DECIMAL(18, 2)
    ) AS Total_Loss,

    CAST(
        SUM([Sales]) AS DECIMAL(18, 2)
    ) AS Total_Sales,

    CAST(
        SUM([Profit]) AS DECIMAL(18, 2)
    ) AS Net_Profit,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage,

    CAST(
        AVG([Discount]) * 100.0
        AS DECIMAL(10, 2)
    ) AS Average_Discount_Percentage

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'East'
  AND [Sub-Category] = 'Bookcases'

GROUP BY
    [Product ID],
    [Product Name]

HAVING ROUND(SUM([Profit]), 2) < 0

ORDER BY
    SUM([Profit]) ASC;

-- EAST BOOKCASES TOP LOSS-MAKING PRODUCT INSPECTION
-- Purpose: Inspect individual transactions for the
--          five products with the largest net losses.

SELECT
    [Order ID],
    [Order Date],
    [Product ID],
    [Product Name],
    [Quantity],
    [Sales],
    [Discount],
    [Profit]

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'East'
  AND [Sub-Category] = 'Bookcases'
  AND [Product ID] IN (
      'FUR-BO-10004834',
      'FUR-BO-10001918',
      'FUR-BO-10004357',
      'FUR-BO-10000780',
      'FUR-BO-10003272'
  )

ORDER BY
    [Product ID],
    [Order Date];

-- EAST BOOKCASES DISCOUNT-BAND PROFITABILITY ANALYSIS
-- Purpose: Measure profitability across discount bands
--          for East Region Bookcases transactions.

SELECT
    CASE
        WHEN [Discount] = 0 THEN '0%'
        WHEN [Discount] <= 0.20 THEN '1-20%'
        WHEN [Discount] <= 0.40 THEN '21-40%'
        WHEN [Discount] <= 0.60 THEN '41-60%'
        ELSE '61-80%'
    END AS Discount_Band,

    COUNT(*) AS Total_Transaction_Rows,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    CAST(
        SUM([Profit]) AS DECIMAL(18, 2)
    ) AS Net_Profit,

    CAST(
        SUM([Sales]) AS DECIMAL(18, 2)
    ) AS Total_Sales,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'East'
  AND [Sub-Category] = 'Bookcases'

GROUP BY
    CASE
        WHEN [Discount] = 0 THEN '0%'
        WHEN [Discount] <= 0.20 THEN '1-20%'
        WHEN [Discount] <= 0.40 THEN '21-40%'
        WHEN [Discount] <= 0.60 THEN '41-60%'
        ELSE '61-80%'
    END

ORDER BY
    MIN([Discount]);

-- EAST SUPPLIES PRODUCT-LEVEL NET PROFITABILITY
-- Purpose: Identify products generating negative
--          net profit in East Region Supplies.

SELECT
    [Product ID],
    [Product Name],

    COUNT(*) AS Total_Rows,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    CAST(
        SUM(CASE
            WHEN [Profit] < 0 THEN [Profit]
            ELSE 0
        END) AS DECIMAL(18, 2)
    ) AS Total_Loss,

    CAST(
        SUM([Sales]) AS DECIMAL(18, 2)
    ) AS Total_Sales,

    CAST(
        SUM([Profit]) AS DECIMAL(18, 2)
    ) AS Net_Profit,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage,

    CAST(
        AVG([Discount]) * 100
        AS DECIMAL(10, 2)
    ) AS Average_Discount_Percentage

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'East'
  AND [Sub-Category] = 'Supplies'

GROUP BY
    [Product ID],
    [Product Name]

HAVING
    ROUND(SUM([Profit]), 2) < 0

ORDER BY
    SUM([Profit]) ASC;

-- EAST SUPPLIES TOP THREE LOSS-MAKING PRODUCT TRANSACTIONS
-- Purpose: Inspect individual transactions behind the
--          largest net losses in East Region Supplies.

SELECT
    [Order ID],
    [Order Date],
    [Product ID],
    [Product Name],
    [Quantity],
    [Sales],
    [Discount],
    [Profit]

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'East'
  AND [Sub-Category] = 'Supplies'
  AND [Product ID] IN (
      'OFF-SU-10002881',
      'OFF-SU-10000646',
      'OFF-SU-10000157'
  )

ORDER BY
    [Product ID],
    [Order Date];

-- =====================================================
-- EAST REGION NEGATIVE SUB-CATEGORY SUMMARY
-- =====================================================
-- Purpose: Consolidate profitability metrics for the
--          three negative-net-profit subcategories.

SELECT
    [Sub-Category],

    COUNT(*) AS Total_Transaction_Rows,

    COUNT(DISTINCT [Order ID]) AS Unique_Orders,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    CAST(
        SUM([Sales]) AS DECIMAL(18, 2)
    ) AS Total_Sales,

    CAST(
        SUM([Profit]) AS DECIMAL(18, 2)
    ) AS Net_Profit,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage,

    CAST(
        AVG([Discount]) * 100
        AS DECIMAL(10, 2)
    ) AS Average_Discount_Percentage

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'East'
  AND [Sub-Category] IN (
      'Tables',
      'Bookcases',
      'Supplies'
  )

GROUP BY
    [Sub-Category]

ORDER BY
    SUM([Profit]) ASC;

-- =====================================================
-- SOUTH REGION SUB-CATEGORY PROFITABILITY ANALYSIS
-- =====================================================
-- Purpose: Rank South Region subcategories by net
--          profitability and identify loss areas.

SELECT
    [Category],
    [Sub-Category],

    COUNT(*) AS Total_Transaction_Rows,

    COUNT(DISTINCT [Order ID]) AS Unique_Orders,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    CAST(
        SUM([Sales]) AS DECIMAL(18, 2)
    ) AS Total_Sales,

    CAST(
        SUM([Profit]) AS DECIMAL(18, 2)
    ) AS Net_Profit,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage,

    CAST(
        AVG([Discount]) * 100
        AS DECIMAL(10, 2)
    ) AS Average_Discount_Percentage

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'South'

GROUP BY
    [Category],
    [Sub-Category]

ORDER BY
    SUM([Profit]) ASC;

-- SOUTH TABLES PRODUCT-LEVEL NET PROFITABILITY
-- Purpose: Identify products generating negative
--          net profit in South Region Tables.

SELECT
    [Product ID],
    [Product Name],

    COUNT(*) AS Total_Rows,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    CAST(
        SUM(CASE
            WHEN [Profit] < 0 THEN [Profit]
            ELSE 0
        END) AS DECIMAL(18, 2)
    ) AS Total_Loss,

    CAST(
        SUM([Sales]) AS DECIMAL(18, 2)
    ) AS Total_Sales,

    CAST(
        SUM([Profit]) AS DECIMAL(18, 2)
    ) AS Net_Profit,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage,

    CAST(
        AVG([Discount]) * 100
        AS DECIMAL(10, 2)
    ) AS Average_Discount_Percentage

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'South'
  AND [Sub-Category] = 'Tables'

GROUP BY
    [Product ID],
    [Product Name]

HAVING
    ROUND(SUM([Profit]), 2) < 0

ORDER BY
    SUM([Profit]) ASC;

-- SOUTH TABLES TOP FIVE LOSS-MAKING PRODUCT TRANSACTIONS
-- Purpose: Inspect individual transactions behind the
--          largest product-level net losses.

SELECT
    [Order ID],
    [Order Date],
    [Product ID],
    [Product Name],
    [Quantity],
    [Sales],
    [Discount],
    [Profit]

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'South'
  AND [Sub-Category] = 'Tables'
  AND [Product ID] IN (
      'FUR-TA-10000198',
      'FUR-TA-10001889',
      'FUR-TA-10001950',
      'FUR-TA-10001768',
      'FUR-TA-10002533'
  )

ORDER BY
    [Product ID],
    [Order Date];

-- SOUTH TABLES DISCOUNT-BAND PROFITABILITY ANALYSIS
-- Purpose: Measure transaction-level profitability
--          across discount bands in South Region Tables.

SELECT
    CASE
        WHEN [Discount] = 0 THEN '0%'
        WHEN [Discount] <= 0.20 THEN '1-20%'
        WHEN [Discount] <= 0.40 THEN '21-40%'
        WHEN [Discount] <= 0.60 THEN '41-60%'
        ELSE '61-80%'
    END AS Discount_Band,

    COUNT(*) AS Total_Transaction_Rows,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    CAST(
        SUM([Profit]) AS DECIMAL(18, 2)
    ) AS Net_Profit,

    CAST(
        SUM([Sales]) AS DECIMAL(18, 2)
    ) AS Total_Sales,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'South'
  AND [Sub-Category] = 'Tables'

GROUP BY
    CASE
        WHEN [Discount] = 0 THEN '0%'
        WHEN [Discount] <= 0.20 THEN '1-20%'
        WHEN [Discount] <= 0.40 THEN '21-40%'
        WHEN [Discount] <= 0.60 THEN '41-60%'
        ELSE '61-80%'
    END

ORDER BY
    MIN([Discount]);

-- SOUTH MACHINES PRODUCT-LEVEL NET PROFITABILITY
-- Purpose: Identify products generating negative
--          net profit in South Region Machines.

SELECT
    [Product ID],
    [Product Name],

    COUNT(*) AS Total_Rows,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    CAST(
        SUM(CASE
            WHEN [Profit] < 0 THEN [Profit]
            ELSE 0
        END) AS DECIMAL(18, 2)
    ) AS Total_Loss,

    CAST(
        SUM([Sales]) AS DECIMAL(18, 2)
    ) AS Total_Sales,

    CAST(
        SUM([Profit]) AS DECIMAL(18, 2)
    ) AS Net_Profit,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage,

    CAST(
        AVG([Discount]) * 100
        AS DECIMAL(10, 2)
    ) AS Average_Discount_Percentage

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'South'
  AND [Sub-Category] = 'Machines'

GROUP BY
    [Product ID],
    [Product Name]

HAVING
    ROUND(SUM([Profit]), 2) < 0

ORDER BY
    SUM([Profit]) ASC;

-- SOUTH MACHINES TOP FIVE LOSS-MAKING PRODUCT TRANSACTIONS
-- Purpose: Inspect individual transactions behind the
--          largest product-level net losses.

SELECT
    [Order ID],
    [Order Date],
    [Product ID],
    [Product Name],
    [Quantity],
    [Sales],
    [Discount],
    [Profit]

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'South'
  AND [Sub-Category] = 'Machines'
  AND [Product ID] IN (
      'TEC-MA-10004125',
      'TEC-MA-10002412',
      'TEC-MA-10002073',
      'TEC-MA-10001856',
      'TEC-MA-10004002'
  )

ORDER BY
    [Product ID],
    [Order Date];

-- SOUTH MACHINES DISCOUNT-BAND PROFITABILITY ANALYSIS
-- Purpose: Measure profitability across discount bands
--          in South Region Machines transactions.

SELECT
    CASE
        WHEN [Discount] = 0 THEN '0%'
        WHEN [Discount] <= 0.20 THEN '1-20%'
        WHEN [Discount] <= 0.40 THEN '21-40%'
        WHEN [Discount] <= 0.60 THEN '41-60%'
        ELSE '61-80%'
    END AS Discount_Band,

    COUNT(*) AS Total_Transaction_Rows,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    CAST(
        SUM([Profit]) AS DECIMAL(18, 2)
    ) AS Net_Profit,

    CAST(
        SUM([Sales]) AS DECIMAL(18, 2)
    ) AS Total_Sales,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'South'
  AND [Sub-Category] = 'Machines'

GROUP BY
    CASE
        WHEN [Discount] = 0 THEN '0%'
        WHEN [Discount] <= 0.20 THEN '1-20%'
        WHEN [Discount] <= 0.40 THEN '21-40%'
        WHEN [Discount] <= 0.60 THEN '41-60%'
        ELSE '61-80%'
    END

ORDER BY
    MIN([Discount]);

-- =====================================================
-- SOUTH REGION NEGATIVE SUB-CATEGORY SUMMARY
-- =====================================================
-- Purpose: Consolidate profitability metrics for the
--          two negative-net-profit subcategories.

SELECT
    [Sub-Category],

    COUNT(*) AS Total_Transaction_Rows,

    COUNT(DISTINCT [Order ID]) AS Unique_Orders,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    CAST(
        SUM([Sales]) AS DECIMAL(18, 2)
    ) AS Total_Sales,

    CAST(
        SUM([Profit]) AS DECIMAL(18, 2)
    ) AS Net_Profit,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage,

    CAST(
        AVG([Discount]) * 100
        AS DECIMAL(10, 2)
    ) AS Average_Discount_Percentage

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'South'
  AND [Sub-Category] IN (
      'Tables',
      'Machines'
  )

GROUP BY
    [Sub-Category]

ORDER BY
    SUM([Profit]) ASC;

-- =====================================================
-- WEST REGION SUB-CATEGORY PROFITABILITY ANALYSIS
-- =====================================================
-- Purpose: Rank West Region subcategories by net
--          profitability and identify loss areas.

SELECT
    [Category],
    [Sub-Category],

    COUNT(*) AS Total_Transaction_Rows,

    COUNT(DISTINCT [Order ID]) AS Unique_Orders,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    CAST(
        SUM([Sales]) AS DECIMAL(18, 2)
    ) AS Total_Sales,

    CAST(
        SUM([Profit]) AS DECIMAL(18, 2)
    ) AS Net_Profit,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage,

    CAST(
        AVG([Discount]) * 100
        AS DECIMAL(10, 2)
    ) AS Average_Discount_Percentage

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'West'

GROUP BY
    [Category],
    [Sub-Category]

ORDER BY
    SUM([Profit]) ASC;

-- WEST BOOKCASES PRODUCT-LEVEL NET PROFITABILITY
-- Purpose: Identify products generating negative
--          net profit in West Region Bookcases.

SELECT
    [Product ID],
    [Product Name],

    COUNT(*) AS Total_Rows,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    CAST(
        SUM(CASE
            WHEN [Profit] < 0 THEN [Profit]
            ELSE 0
        END) AS DECIMAL(18, 2)
    ) AS Total_Loss,

    CAST(
        SUM([Sales]) AS DECIMAL(18, 2)
    ) AS Total_Sales,

    CAST(
        SUM([Profit]) AS DECIMAL(18, 2)
    ) AS Net_Profit,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage,

    CAST(
        AVG([Discount]) * 100
        AS DECIMAL(10, 2)
    ) AS Average_Discount_Percentage

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'West'
  AND [Sub-Category] = 'Bookcases'

GROUP BY
    [Product ID],
    [Product Name]

HAVING
    ROUND(SUM([Profit]), 2) < 0

ORDER BY
    SUM([Profit]) ASC;

-- WEST BOOKCASES TOP FIVE LOSS-MAKING PRODUCT TRANSACTIONS
-- Purpose: Inspect individual transactions behind the
--          largest product-level net losses.

SELECT
    [Order ID],
    [Order Date],
    [Product ID],
    [Product Name],
    [Quantity],
    [Sales],
    [Discount],
    [Profit]

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'West'
  AND [Sub-Category] = 'Bookcases'
  AND [Product ID] IN (
      'FUR-BO-10001972',
      'FUR-BO-10002613',
      'FUR-BO-10004467',
      'FUR-BO-10003546',
      'FUR-BO-10002268'
  )

ORDER BY
    [Product ID],
    [Order Date];

-- WEST BOOKCASES DISCOUNT-BAND PROFITABILITY
-- Purpose: Compare transaction losses and net profitability
--          across discount bands in West Bookcases.

SELECT
    CASE
        WHEN [Discount] = 0 THEN '0%'
        WHEN [Discount] <= 0.20 THEN '1-20%'
        WHEN [Discount] <= 0.40 THEN '21-40%'
        WHEN [Discount] <= 0.60 THEN '41-60%'
        ELSE '61-80%'
    END AS Discount_Band,

    COUNT(*) AS Total_Transaction_Rows,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    CAST(
        SUM([Profit]) AS DECIMAL(18, 2)
    ) AS Net_Profit,

    CAST(
        SUM([Sales]) AS DECIMAL(18, 2)
    ) AS Total_Sales,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'West'
  AND [Sub-Category] = 'Bookcases'

GROUP BY
    CASE
        WHEN [Discount] = 0 THEN '0%'
        WHEN [Discount] <= 0.20 THEN '1-20%'
        WHEN [Discount] <= 0.40 THEN '21-40%'
        WHEN [Discount] <= 0.60 THEN '41-60%'
        ELSE '61-80%'
    END

ORDER BY
    MIN([Discount]);

-- WEST MACHINES PRODUCT-LEVEL NET PROFITABILITY
-- Purpose: Identify products generating negative
--          net profit in West Region Machines.

SELECT
    [Product ID],
    [Product Name],

    COUNT(*) AS Total_Rows,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    CAST(
        SUM(CASE
            WHEN [Profit] < 0 THEN [Profit]
            ELSE 0
        END) AS DECIMAL(18, 2)
    ) AS Total_Loss,

    CAST(
        SUM([Sales]) AS DECIMAL(18, 2)
    ) AS Total_Sales,

    CAST(
        SUM([Profit]) AS DECIMAL(18, 2)
    ) AS Net_Profit,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage,

    CAST(
        AVG([Discount]) * 100
        AS DECIMAL(10, 2)
    ) AS Average_Discount_Percentage

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'West'
  AND [Sub-Category] = 'Machines'

GROUP BY
    [Product ID],
    [Product Name]

HAVING
    ROUND(SUM([Profit]), 2) < 0

ORDER BY
    SUM([Profit]) ASC;

-- WEST MACHINES LOSS-MAKING PRODUCT TRANSACTIONS
-- Purpose: Inspect individual transactions behind
--          negative net profit in West Machines.

SELECT
    [Order ID],
    [Order Date],
    [Product ID],
    [Product Name],
    [Quantity],
    [Sales],
    [Discount],
    [Profit]

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'West'
  AND [Sub-Category] = 'Machines'
  AND [Product ID] IN (
      'TEC-MA-10000822',
      'TEC-MA-10001695',
      'TEC-MA-10003356',
      'TEC-MA-10003337',
      'TEC-MA-10001148',
      'TEC-MA-10004086'
  )

ORDER BY
    [Product ID],
    [Order Date];

-- WEST MACHINES DISCOUNT-BAND PROFITABILITY
-- Purpose: Compare transaction losses and net profitability
--          across discount bands in West Machines.

SELECT
    CASE
        WHEN [Discount] = 0 THEN '0%'
        WHEN [Discount] <= 0.20 THEN '1-20%'
        WHEN [Discount] <= 0.40 THEN '21-40%'
        WHEN [Discount] <= 0.60 THEN '41-60%'
        ELSE '61-80%'
    END AS Discount_Band,

    COUNT(*) AS Total_Transaction_Rows,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    CAST(
        SUM([Profit]) AS DECIMAL(18, 2)
    ) AS Net_Profit,

    CAST(
        SUM([Sales]) AS DECIMAL(18, 2)
    ) AS Total_Sales,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage

FROM dbo.vw_Orders_Stage

WHERE [Region] = 'West'
  AND [Sub-Category] = 'Machines'

GROUP BY
    CASE
        WHEN [Discount] = 0 THEN '0%'
        WHEN [Discount] <= 0.20 THEN '1-20%'
        WHEN [Discount] <= 0.40 THEN '21-40%'
        WHEN [Discount] <= 0.60 THEN '41-60%'
        ELSE '61-80%'
    END

ORDER BY
    MIN([Discount]);

-- =====================================================
-- SUBCATEGORY PROFITABILITY ANALYSIS
-- =====================================================
-- Objective: Investigate loss-making subcategories,
--            analyse product-level and transaction-level
--            profitability, and compare regional performance.

-- CROSS-REGION NEGATIVE SUBCATEGORY COMPARISON
-- Purpose: Identify subcategories with negative net profit
--          across regions and compare their profitability.

WITH RegionalSubcategoryProfit AS
(
    SELECT
        [Sub-Category],
        [Region],
        SUM([Profit]) AS Regional_Net_Profit
    FROM dbo.vw_Orders_Stage
    GROUP BY
        [Sub-Category],
        [Region]
)

SELECT
    [Sub-Category],

    SUM(CASE
        WHEN Regional_Net_Profit < 0 THEN 1
        ELSE 0
    END) AS Regions_With_Negative_Profit,

    SUM(CASE WHEN [Region] = 'Central'
        THEN Regional_Net_Profit ELSE 0 END) AS Central_Net_Profit,

    SUM(CASE WHEN [Region] = 'East'
        THEN Regional_Net_Profit ELSE 0 END) AS East_Net_Profit,

    SUM(CASE WHEN [Region] = 'South'
        THEN Regional_Net_Profit ELSE 0 END) AS South_Net_Profit,

    SUM(CASE WHEN [Region] = 'West'
        THEN Regional_Net_Profit ELSE 0 END) AS West_Net_Profit,

    CAST(
        SUM(Regional_Net_Profit) AS DECIMAL(18, 2)
    ) AS Overall_Net_Profit

FROM RegionalSubcategoryProfit

GROUP BY [Sub-Category]

HAVING SUM(CASE
    WHEN Regional_Net_Profit < 0 THEN 1
    ELSE 0
END) > 0

ORDER BY
    Regions_With_Negative_Profit DESC,
    Overall_Net_Profit ASC;



-- OVERALL TABLES PRODUCT-LEVEL NET PROFITABILITY
-- Purpose: Identify products contributing to negative
--          net profit across all four regions.

SELECT
    [Product ID],
    [Product Name],

    COUNT(*) AS Total_Rows,

    COUNT(DISTINCT [Region]) AS Regions_Represented,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    CAST(
        SUM(CASE
            WHEN [Profit] < 0 THEN [Profit]
            ELSE 0
        END) AS DECIMAL(18, 2)
    ) AS Total_Loss,

    CAST(
        SUM([Sales]) AS DECIMAL(18, 2)
    ) AS Total_Sales,

    CAST(
        SUM([Profit]) AS DECIMAL(18, 2)
    ) AS Net_Profit,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage,

    CAST(
        AVG([Discount]) * 100
        AS DECIMAL(10, 2)
    ) AS Average_Discount_Percentage

FROM dbo.vw_Orders_Stage

WHERE [Sub-Category] = 'Tables'

GROUP BY
    [Product ID],
    [Product Name]

HAVING
    ROUND(SUM([Profit]), 2) < 0

ORDER BY
    SUM([Profit]) ASC;

-- OVERALL TABLES TOP FIVE LOSS-MAKING PRODUCT TRANSACTIONS
-- Purpose: Inspect individual transactions behind the
--          largest overall Tables product-level losses.

SELECT
    [Order ID],
    [Order Date],
    [Region],
    [Product ID],
    [Product Name],
    [Quantity],
    [Sales],
    [Discount],
    [Profit]

FROM dbo.vw_Orders_Stage

WHERE [Sub-Category] = 'Tables'
  AND [Product ID] IN (
      'FUR-TA-10000198',
      'FUR-TA-10001889',
      'FUR-TA-10001950',
      'FUR-TA-10004289',
      'FUR-TA-10004154'
  )

ORDER BY
    [Product ID],
    [Order Date];

-- OVERALL TABLES DISCOUNT-BAND PROFITABILITY
-- Purpose: Compare transaction losses and net profitability
--          across discount bands for all Tables transactions.

SELECT
    CASE
        WHEN [Discount] = 0 THEN '0%'
        WHEN [Discount] <= 0.20 THEN '1-20%'
        WHEN [Discount] <= 0.40 THEN '21-40%'
        WHEN [Discount] <= 0.60 THEN '41-60%'
        ELSE '61-80%'
    END AS Discount_Band,

    COUNT(*) AS Total_Transaction_Rows,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    CAST(
        SUM([Profit]) AS DECIMAL(18, 2)
    ) AS Net_Profit,

    CAST(
        SUM([Sales]) AS DECIMAL(18, 2)
    ) AS Total_Sales,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage

FROM dbo.vw_Orders_Stage

WHERE [Sub-Category] = 'Tables'

GROUP BY
    CASE
        WHEN [Discount] = 0 THEN '0%'
        WHEN [Discount] <= 0.20 THEN '1-20%'
        WHEN [Discount] <= 0.40 THEN '21-40%'
        WHEN [Discount] <= 0.60 THEN '41-60%'
        ELSE '61-80%'
    END

ORDER BY
    MIN([Discount]);


-- OVERALL BOOKCASES PRODUCT-LEVEL NET PROFITABILITY
-- Purpose: Identify products contributing to negative
--          net profit across all four regions.

SELECT
    [Product ID],
    [Product Name],

    COUNT(*) AS Total_Rows,

    COUNT(DISTINCT [Region]) AS Regions_Represented,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    CAST(
        SUM(CASE
            WHEN [Profit] < 0 THEN [Profit]
            ELSE 0
        END) AS DECIMAL(18, 2)
    ) AS Total_Loss,

    CAST(
        SUM([Sales]) AS DECIMAL(18, 2)
    ) AS Total_Sales,

    CAST(
        SUM([Profit]) AS DECIMAL(18, 2)
    ) AS Net_Profit,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage,

    CAST(
        AVG([Discount]) * 100
        AS DECIMAL(10, 2)
    ) AS Average_Discount_Percentage

FROM dbo.vw_Orders_Stage

WHERE [Sub-Category] = 'Bookcases'

GROUP BY
    [Product ID],
    [Product Name]

HAVING
    ROUND(SUM([Profit]), 2) < 0

ORDER BY
    SUM([Profit]) ASC;

-- OVERALL BOOKCASES TOP FIVE LOSS-MAKING PRODUCT TRANSACTIONS
-- Purpose: Inspect individual transactions behind the
--          largest overall Bookcases product-level losses.

SELECT
    [Order ID],
    [Order Date],
    [Region],
    [Product ID],
    [Product Name],
    [Quantity],
    [Sales],
    [Discount],
    [Profit]

FROM dbo.vw_Orders_Stage

WHERE [Sub-Category] = 'Bookcases'
  AND [Product ID] IN (
      'FUR-BO-10001972',
      'FUR-BO-10000780',
      'FUR-BO-10003272',
      'FUR-BO-10004834',
      'FUR-BO-10004467'
  )

ORDER BY
    [Product ID],
    [Order Date];

-- OVERALL BOOKCASES DISCOUNT-BAND PROFITABILITY
-- Purpose: Compare transaction losses and net profitability
--          across discount bands for all Bookcases transactions.

SELECT
    CASE
        WHEN [Discount] = 0 THEN '0%'
        WHEN [Discount] <= 0.20 THEN '1-20%'
        WHEN [Discount] <= 0.40 THEN '21-40%'
        WHEN [Discount] <= 0.60 THEN '41-60%'
        ELSE '61-80%'
    END AS Discount_Band,

    COUNT(*) AS Total_Transaction_Rows,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    CAST(
        SUM([Profit]) AS DECIMAL(18, 2)
    ) AS Net_Profit,

    CAST(
        SUM([Sales]) AS DECIMAL(18, 2)
    ) AS Total_Sales,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage

FROM dbo.vw_Orders_Stage

WHERE [Sub-Category] = 'Bookcases'

GROUP BY
    CASE
        WHEN [Discount] = 0 THEN '0%'
        WHEN [Discount] <= 0.20 THEN '1-20%'
        WHEN [Discount] <= 0.40 THEN '21-40%'
        WHEN [Discount] <= 0.60 THEN '41-60%'
        ELSE '61-80%'
    END

ORDER BY
    MIN([Discount]);

-- BOOKCASES REGIONAL PROFITABILITY COMPARISON
-- Purpose: Compare Bookcases sales, profit and loss-making
--          transactions across all four regions.

SELECT
    [Region],

    COUNT(*) AS Total_Transaction_Rows,

    COUNT(DISTINCT [Order ID]) AS Distinct_Orders,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    CAST(
        SUM([Sales]) AS DECIMAL(18, 2)
    ) AS Total_Sales,

    CAST(
        SUM([Profit]) AS DECIMAL(18, 2)
    ) AS Net_Profit,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage,

    CAST(
        AVG([Discount]) * 100
        AS DECIMAL(10, 2)
    ) AS Average_Discount_Percentage

FROM dbo.vw_Orders_Stage

WHERE [Sub-Category] = 'Bookcases'

GROUP BY
    [Region]

ORDER BY
    SUM([Profit]) ASC;

-- SOUTH REGION BOOKCASES PRODUCT-LEVEL PROFITABILITY
-- Purpose: Identify products contributing to positive
--          and negative Bookcases profitability in South.

SELECT
    [Product ID],
    [Product Name],

    COUNT(*) AS Total_Rows,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    CAST(
        SUM([Sales]) AS DECIMAL(18, 2)
    ) AS Total_Sales,

    CAST(
        SUM([Profit]) AS DECIMAL(18, 2)
    ) AS Net_Profit,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage,

    CAST(
        AVG([Discount]) * 100
        AS DECIMAL(10, 2)
    ) AS Average_Discount_Percentage

FROM dbo.vw_Orders_Stage

WHERE [Sub-Category] = 'Bookcases'
  AND [Region] = 'South'

GROUP BY
    [Product ID],
    [Product Name]

ORDER BY
    SUM([Profit]) DESC;

-- SOUTH REGION BOOKCASES DISCOUNT-BAND PROFITABILITY
-- Purpose: Examine the relationship between discount bands
--          and transaction profitability in South.

SELECT
    CASE
        WHEN [Discount] = 0 THEN '0%'
        WHEN [Discount] <= 0.20 THEN '1-20%'
        WHEN [Discount] <= 0.40 THEN '21-40%'
        WHEN [Discount] <= 0.60 THEN '41-60%'
        ELSE '61-80%'
    END AS Discount_Band,

    COUNT(*) AS Total_Transaction_Rows,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    CAST(
        SUM([Profit]) AS DECIMAL(18, 2)
    ) AS Net_Profit,

    CAST(
        SUM([Sales]) AS DECIMAL(18, 2)
    ) AS Total_Sales,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage

FROM dbo.vw_Orders_Stage

WHERE [Sub-Category] = 'Bookcases'
  AND [Region] = 'South'

GROUP BY
    CASE
        WHEN [Discount] = 0 THEN '0%'
        WHEN [Discount] <= 0.20 THEN '1-20%'
        WHEN [Discount] <= 0.40 THEN '21-40%'
        WHEN [Discount] <= 0.60 THEN '41-60%'
        ELSE '61-80%'
    END

ORDER BY
    MIN([Discount]);

-- OVERALL SUPPLIES PRODUCT-LEVEL NET PROFITABILITY
-- Purpose: Identify products contributing to negative
--          net profit across all four regions.

SELECT
    [Product ID],
    [Product Name],

    COUNT(*) AS Total_Rows,

    COUNT(DISTINCT [Region]) AS Regions_Represented,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    CAST(
        SUM(CASE
            WHEN [Profit] < 0 THEN [Profit]
            ELSE 0
        END) AS DECIMAL(18, 2)
    ) AS Total_Loss,

    CAST(
        SUM([Sales]) AS DECIMAL(18, 2)
    ) AS Total_Sales,

    CAST(
        SUM([Profit]) AS DECIMAL(18, 2)
    ) AS Net_Profit,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage,

    CAST(
        AVG([Discount]) * 100
        AS DECIMAL(10, 2)
    ) AS Average_Discount_Percentage

FROM dbo.vw_Orders_Stage

WHERE [Sub-Category] = 'Supplies'

GROUP BY
    [Product ID],
    [Product Name]

HAVING
    ROUND(SUM([Profit]), 2) < 0

ORDER BY
    SUM([Profit]) ASC;

-- OVERALL SUPPLIES TOP FOUR LOSS-MAKING PRODUCT TRANSACTIONS
-- Purpose: Inspect individual transactions behind the
--          largest Supplies product-level losses.

SELECT
    [Order ID],
    [Order Date],
    [Region],
    [Product ID],
    [Product Name],
    [Quantity],
    [Sales],
    [Discount],
    [Profit]

FROM dbo.vw_Orders_Stage

WHERE [Sub-Category] = 'Supplies'
  AND [Product ID] IN (
      'OFF-SU-10002881',
      'OFF-SU-10000646',
      'OFF-SU-10000151',
      'OFF-SU-10000157'
  )

ORDER BY
    [Product ID],
    [Order Date];

-- OVERALL SUPPLIES DISCOUNT-BAND PROFITABILITY
-- Purpose: Compare transaction losses and net profitability
--          across discount bands for all Supplies transactions.

SELECT
    CASE
        WHEN [Discount] = 0 THEN '0%'
        WHEN [Discount] <= 0.20 THEN '1-20%'
        WHEN [Discount] <= 0.40 THEN '21-40%'
        WHEN [Discount] <= 0.60 THEN '41-60%'
        ELSE '61-80%'
    END AS Discount_Band,

    COUNT(*) AS Total_Transaction_Rows,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    CAST(
        SUM([Profit]) AS DECIMAL(18, 2)
    ) AS Net_Profit,

    CAST(
        SUM([Sales]) AS DECIMAL(18, 2)
    ) AS Total_Sales,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage

FROM dbo.vw_Orders_Stage

WHERE [Sub-Category] = 'Supplies'

GROUP BY
    CASE
        WHEN [Discount] = 0 THEN '0%'
        WHEN [Discount] <= 0.20 THEN '1-20%'
        WHEN [Discount] <= 0.40 THEN '21-40%'
        WHEN [Discount] <= 0.60 THEN '41-60%'
        ELSE '61-80%'
    END

ORDER BY
    MIN([Discount]);

-- SUPPLIES REGIONAL PROFITABILITY COMPARISON
-- Purpose: Compare Supplies sales, profit and loss-making
--          transactions across all four regions.

SELECT
    [Region],

    COUNT(*) AS Total_Transaction_Rows,

    COUNT(DISTINCT [Order ID]) AS Distinct_Orders,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    CAST(
        SUM([Sales]) AS DECIMAL(18, 2)
    ) AS Total_Sales,

    CAST(
        SUM([Profit]) AS DECIMAL(18, 2)
    ) AS Net_Profit,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage,

    CAST(
        AVG([Discount]) * 100
        AS DECIMAL(10, 2)
    ) AS Average_Discount_Percentage

FROM dbo.vw_Orders_Stage

WHERE [Sub-Category] = 'Supplies'

GROUP BY
    [Region]

ORDER BY
    SUM([Profit]) ASC;

-- OVERALL NEGATIVE SUBCATEGORY PROFITABILITY COMPARISON
-- Purpose: Compare the three loss-making subcategories
--          across sales, profit and transaction losses.

SELECT
    [Sub-Category],

    COUNT(*) AS Total_Transaction_Rows,

    COUNT(DISTINCT [Order ID]) AS Distinct_Orders,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    CAST(
        SUM([Sales]) AS DECIMAL(18, 2)
    ) AS Total_Sales,

    CAST(
        SUM([Profit]) AS DECIMAL(18, 2)
    ) AS Net_Profit,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage

FROM dbo.vw_Orders_Stage

WHERE [Sub-Category] IN (
    'Tables',
    'Bookcases',
    'Supplies'
)

GROUP BY
    [Sub-Category]

ORDER BY
    SUM([Profit]) ASC;

-- REGIONAL PROFITABILITY OF NEGATIVE SUBCATEGORIES
-- Purpose: Compare Tables, Bookcases and Supplies
--          profitability across all four regions.

SELECT
    [Region],
    [Sub-Category],

    COUNT(*) AS Total_Transaction_Rows,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    CAST(
        SUM([Sales]) AS DECIMAL(18, 2)
    ) AS Total_Sales,

    CAST(
        SUM([Profit]) AS DECIMAL(18, 2)
    ) AS Net_Profit,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage

FROM dbo.vw_Orders_Stage

WHERE [Sub-Category] IN (
    'Tables',
    'Bookcases',
    'Supplies'
)

GROUP BY
    [Region],
    [Sub-Category]

ORDER BY
    [Sub-Category],
    SUM([Profit]) ASC;

-- =====================================================
-- REGIONAL COMBINED PROFITABILITY IMPACT
-- =====================================================

-- Purpose: Measure the combined financial impact of
--          Tables, Bookcases and Supplies in each region.

SELECT
    [Region],

    COUNT(*) AS Total_Transaction_Rows,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    CAST(
        SUM([Sales]) AS DECIMAL(18, 2)
    ) AS Total_Sales,

    CAST(
        SUM([Profit]) AS DECIMAL(18, 2)
    ) AS Net_Profit,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage

FROM dbo.vw_Orders_Stage

WHERE [Sub-Category] IN (
    'Tables',
    'Bookcases',
    'Supplies'
)

GROUP BY
    [Region]

ORDER BY
    SUM([Profit]) ASC;

-- =====================================================
-- OVERALL COMBINED PROFITABILITY IMPACT
-- =====================================================

-- Purpose: Measure the combined financial impact of
--          Tables, Bookcases and Supplies across the
--          entire business.

SELECT

    COUNT(*) AS Total_Transaction_Rows,

    COUNT(DISTINCT [Order ID]) AS Distinct_Orders,

    SUM(CASE
        WHEN [Profit] < 0 THEN 1
        ELSE 0
    END) AS Loss_Making_Rows,

    CAST(
        SUM([Sales]) AS DECIMAL(18, 2)
    ) AS Total_Sales,

    CAST(
        SUM([Profit]) AS DECIMAL(18, 2)
    ) AS Net_Profit,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10, 2)
    ) AS Profit_Margin_Percentage

FROM dbo.vw_Orders_Stage

WHERE [Sub-Category] IN (
    'Tables',
    'Bookcases',
    'Supplies'
);

-- =====================================================
-- END OF SUBCATEGORY PROFITABILITY ANALYSIS
-- =====================================================

-- Analysis completed:
-- 1. Regional profitability analysis
-- 2. Product-level loss investigation
-- 3. Transaction-level profitability analysis
-- 4. Discount-band profitability analysis
-- 5. Overall subcategory comparison
-- 6. Consolidated four-region comparison
-- 7. Combined regional profitability impact
-- 8. Overall combined profitability impact
