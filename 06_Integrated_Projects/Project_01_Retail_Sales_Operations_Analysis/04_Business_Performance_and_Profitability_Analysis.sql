USE SuperstoreDB;
GO

/* =================================================================
   STAGE 1: BUSINESS PERFORMANCE & PROFITABILITY ANALYSIS
   -----------------------------------------------------------------
   PURPOSE:
   Assess business performance, identify sales and profitability
   trends, compare product performance, and investigate profit drivers.

   REPORTING SCOPE:
   Queries 1-9 use the full dataset available in the staging view.
   They include records with Order Dates after 30 November 2026.
   Therefore, annual and monthly results are full-dataset results,
   not cutoff-adjusted reporting-period results.

   The Excel-SQL YTD reconciliation at the end is separately scoped
   to January-November for 2025 and 2026.

   DATA QUALITY NOTE:
   Product-level results require caution because 32 Product IDs were
   found associated with multiple distinct Product Names. The source
   data has been retained without modifying those mappings.
   ================================================================= */


/* ------------------------------------------------------------
   STEP 1: STAGING VIEW INSPECTION

   Objective: Verify the staging view and its transaction columns.

   Purpose: 
   Confirm that the prepared dataset is accessible and contains
   the required fields for subsequent analysis.
   ------------------------------------------------------------ */

SELECT TOP 5 *
FROM dbo.vw_Orders_Stage;
GO

/* ------------------------------------------------------------
   STEP 2: DATASET COUNT VALIDATION

   Objective:
   Verify total records, unique row IDs and distinct customer orders.

   Purpose:
   Establish the dataset's record count and verify row-level
   identifier uniqueness before conducting business analysis.
   ------------------------------------------------------------ */

SELECT
    COUNT(*) AS Total_Records,
    COUNT(DISTINCT [Row ID]) AS Unique_Row_IDs,
    COUNT(DISTINCT [Order ID]) AS Unique_Orders
FROM dbo.vw_Orders_Stage;
GO

-- QUERY 1: OVERALL BUSINESS PERFORMANCE
-- Objective: Evaluate overall sales, profit, orders, quantity and profitability.
-- Purpose: Establish a baseline of the business's overall financial performance.

SELECT
    SUM([Sales]) AS Total_Sales,

    SUM([Profit]) AS Total_Profit,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10,2)
    ) AS Profit_Margin_Percentage,

    COUNT(DISTINCT [Order ID]) AS Total_Orders,

    SUM([Quantity]) AS Total_Quantity_Sold,

    CAST(
        SUM([Sales]) * 1.0 /
        NULLIF(COUNT(DISTINCT [Order ID]), 0)
        AS DECIMAL(10,2)
    ) AS Average_Order_Value,

    CAST(
        SUM([Profit]) * 1.0 /
        NULLIF(COUNT(DISTINCT [Order ID]), 0)
        AS DECIMAL(10,2)
    ) AS Average_Profit_Per_Order

FROM dbo.vw_Orders_Stage;
GO

-- QUERY 2: YEAR-WISE BUSINESS PERFORMANCE
-- Objective: Analyse annual sales, profitability and order performance.
-- Purpose: Identify annual growth patterns and changes in profitability.

SELECT
    [Order Year],

    SUM([Sales]) AS Total_Sales,

    SUM([Profit]) AS Total_Profit,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10,2)
    ) AS Profit_Margin_Percentage,

    COUNT(DISTINCT [Order ID]) AS Total_Orders,

    SUM([Quantity]) AS Total_Quantity_Sold

FROM dbo.vw_Orders_Stage

GROUP BY [Order Year]

ORDER BY [Order Year];
GO

-- QUERY 3: MONTHLY BUSINESS PERFORMANCE
-- Objective: Measure monthly sales, profit, profit margin,
-- order volume and quantity sold.
-- Purpose: Identify monthly performance trends, fluctuations 
-- and periods of stronger or weaker business performance.

-- Note:
-- The analysis uses the year-month field to preserve chronological
-- monthly reporting across multiple years.

SELECT
    [Order Month],

    SUM([Sales]) AS Total_Sales,
    SUM([Profit]) AS Total_Profit,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10,2)
    ) AS Profit_Margin_Percentage,

    COUNT(DISTINCT [Order ID]) AS Total_Orders,

    SUM([Quantity]) AS Total_Quantity_Sold

FROM dbo.vw_Orders_Stage

GROUP BY [Order Month]
ORDER BY [Order Month];
GO

-- QUERY 4: CATEGORY-WISE BUSINESS PERFORMANCE
-- Objective: Measure sales, profit, profit margin, order volume 
-- and quantity sold across product categories.
-- Purpose: Compare category-level contributions to overall 
-- business performance and identify profitability differences.

-- Note: 
-- Distinct order counts can overlap across categories because
-- one order may contain products from multiple categories.

SELECT
    [Category],

    SUM([Sales]) AS Total_Sales,

    SUM([Profit]) AS Total_Profit,

    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10,2)
    ) AS Profit_Margin_Percentage,

    COUNT(DISTINCT [Order ID]) AS Total_Orders,

    SUM([Quantity]) AS Total_Quantity_Sold

FROM dbo.vw_Orders_Stage

GROUP BY [Category]

ORDER BY Total_Sales DESC;
GO

-- QUERY 5: SUBCATEGORY PERFORMANCE
-- Objective: Compare sales, profit and profitability across
-- product subcategories.
-- Purpose: Identify subcategories with strong and weak profitability.

-- Note:
-- Distinct order counts can overlap across subcategories because
-- one order may contain products from multiple subcategories.

SELECT
    [Category],
    [Sub-Category],
    SUM([Sales]) AS Total_Sales,
    SUM([Profit]) AS Total_Profit,
    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10,2)
    ) AS Profit_Margin_Percentage,
    COUNT(DISTINCT [Order ID]) AS Total_Orders,
    SUM([Quantity]) AS Total_Quantity_Sold
FROM dbo.vw_Orders_Stage
GROUP BY
    [Category],
    [Sub-Category]
ORDER BY
    Total_Profit DESC;
GO

-- QUERY 6: REGIONAL PERFORMANCE
-- Objective: Analyse sales, profit and order performance across regions.
-- Purpose: Identify regional differences in business performance.

SELECT
    [Region],
    SUM([Sales]) AS Total_Sales,
    SUM([Profit]) AS Total_Profit,
    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10,2)
    ) AS Profit_Margin_Percentage,
    COUNT(DISTINCT [Order ID]) AS Total_Orders,
    SUM([Quantity]) AS Total_Quantity_Sold
FROM dbo.vw_Orders_Stage
GROUP BY [Region]
ORDER BY Total_Sales DESC;
GO

-- QUERY 7: PRODUCT PERFORMANCE
-- Objective: Evaluate product-level sales, profit and order performance.
-- Purpose: Identify products with the highest profit contributions
-- while comparing their sales and overall profitability.

-- Limitation:
-- Product IDs associated with multiple product names are retained
-- as separate Product ID-Product Name combinations. 
-- Product-level findings should be interpreted with this 
-- source-data limitation in mind.

-- Note:
-- Distinct order counts can overlap across products because
-- one order may contain multiple products.

SELECT
    [Product ID],
    [Product Name],
    [Category],
    [Sub-Category],
    SUM([Sales]) AS Total_Sales,
    SUM([Profit]) AS Total_Profit,
    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10,2)
    ) AS Profit_Margin_Percentage,
    COUNT(DISTINCT [Order ID]) AS Total_Orders,
    SUM([Quantity]) AS Total_Quantity_Sold
FROM dbo.vw_Orders_Stage
GROUP BY
    [Product ID],
    [Product Name],
    [Category],
    [Sub-Category]
ORDER BY
    Total_Profit DESC;
GO

-- QUERY 8: DISCOUNT-WISE PROFITABILITY
-- Objective: Examine the association between discount levels, sales and profitability.
-- Purpose: Compare profitability across discount levels.

-- Note:
-- Distinct order counts can overlap across discount levels because
-- one order may contain line items with different discount rates.
-- The analysis identifies associations, not causation.

SELECT
    [Discount],
    SUM([Sales]) AS Total_Sales,
    SUM([Profit]) AS Total_Profit,
    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10,2)
    ) AS Profit_Margin_Percentage,
    COUNT(DISTINCT [Order ID]) AS Total_Orders,
    SUM([Quantity]) AS Total_Quantity_Sold
FROM dbo.vw_Orders_Stage
GROUP BY [Discount]
ORDER BY [Discount];
GO

-- QUERY 9: LOSS-MAKING PRODUCTS
-- Objective: Identify products generating negative total profit.
-- Purpose: Highlight products requiring further profitability investigation.

-- Note:
-- Results are grouped by Product ID and Product Name because some
-- Product IDs are associated with multiple distinct product names.
-- Profit is rounded to two decimal places in the HAVING condition
-- to avoid treating floating-point near-zero values as actual losses.

SELECT
    [Product ID],
    [Product Name],
    [Category],
    [Sub-Category],
    SUM([Sales]) AS Total_Sales,
    SUM([Profit]) AS Total_Profit,
    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10,2)
    ) AS Profit_Margin_Percentage,
    SUM([Quantity]) AS Total_Quantity_Sold,
    COUNT(DISTINCT [Order ID]) AS Total_Orders
FROM dbo.vw_Orders_Stage
GROUP BY
    [Product ID],
    [Product Name],
    [Category],
    [Sub-Category]
HAVING ROUND(SUM([Profit]), 2) < 0
ORDER BY Total_Profit ASC;
GO

/* ============================================================
   ADDITIONAL DATA QUALITY INVESTIGATION
   ============================================================ */

/* ------------------------------------------------------------
   DATA QUALITY CHECK: PRODUCT ID AND PRODUCT NAME CONSISTENCY
   Objective: Identify Product IDs associated with multiple
              distinct product names.
   ------------------------------------------------------------ */

SELECT
    [Product ID],
    COUNT(DISTINCT [Product Name]) AS Distinct_Product_Names,
    COUNT(*) AS Transaction_Rows
FROM dbo.vw_Orders_Stage
GROUP BY [Product ID]
HAVING COUNT(DISTINCT [Product Name]) > 1
ORDER BY Distinct_Product_Names DESC, [Product ID];
GO

/* ------------------------------------------------------------
   DATA QUALITY CHECK: DETAILS OF INCONSISTENT PRODUCT IDs
   Objective: Examine product names and transaction details
              for Product IDs associated with multiple names.
   ------------------------------------------------------------ */

WITH Inconsistent_Product_IDs AS
(
    SELECT
        [Product ID]
    FROM dbo.vw_Orders_Stage
    GROUP BY [Product ID]
    HAVING COUNT(DISTINCT [Product Name]) > 1
)

SELECT
    O.[Product ID],
    O.[Product Name],
    O.[Category],
    O.[Sub-Category],
    COUNT(*) AS Transaction_Rows,
    COUNT(DISTINCT O.[Order ID]) AS Total_Orders,
    SUM(O.[Sales]) AS Total_Sales,
    SUM(O.[Profit]) AS Total_Profit
FROM dbo.vw_Orders_Stage AS O
INNER JOIN Inconsistent_Product_IDs AS I
    ON O.[Product ID] = I.[Product ID]
GROUP BY
    O.[Product ID],
    O.[Product Name],
    O.[Category],
    O.[Sub-Category]
ORDER BY
    O.[Product ID],
    O.[Product Name];
GO

/* ------------------------------------------------------------
   DATA QUALITY CHECK: FINANCIAL IMPACT OF PRODUCT ID
   INCONSISTENCIES

   Objective:
   Quantify the transaction records, sales and profit
   associated with Product IDs mapped to multiple names.
   ------------------------------------------------------------ */

WITH Inconsistent_Product_IDs AS
(
    SELECT
        [Product ID]
    FROM dbo.vw_Orders_Stage
    GROUP BY [Product ID]
    HAVING COUNT(DISTINCT [Product Name]) > 1
),
Affected_Product_Summary AS
(
    SELECT
        O.[Product ID],
        COUNT(*) AS Transaction_Rows,
        SUM(O.[Sales]) AS Total_Sales,
        SUM(O.[Profit]) AS Total_Profit
    FROM dbo.vw_Orders_Stage AS O
    INNER JOIN Inconsistent_Product_IDs AS I
        ON O.[Product ID] = I.[Product ID]
    GROUP BY O.[Product ID]
)

SELECT
    COUNT(*) AS Affected_Product_IDs,
    SUM(Transaction_Rows) AS Affected_Transaction_Rows,
    SUM(Total_Sales) AS Affected_Total_Sales,
    SUM(Total_Profit) AS Affected_Total_Profit
FROM Affected_Product_Summary;
GO

/* ============================================================
   EXCEL–SQL RECONCILIATION
   CHECK 1: CUSTOMER AND DISCOUNT METRICS
   ============================================================ */

SELECT
    COUNT(DISTINCT [Customer ID]) AS Unique_Customers,
    AVG([Discount]) * 100 AS Average_Discount_Percentage,
    SUM([Sales]) * 1.0 /
        NULLIF(COUNT(DISTINCT [Customer ID]), 0)
        AS Average_Sales_Per_Customer
FROM dbo.vw_Orders_Stage;
GO


/* ============================================================
   EXCEL–SQL RECONCILIATION
   CHECK 2: YEAR-TO-DATE PERFORMANCE
   Reporting period: January-November
   Reporting cutoff: 30 November 2026
   ============================================================ */

SELECT
    YEAR([Order Date]) AS Order_Year,
    SUM([Sales]) AS YTD_Sales,
    SUM([Profit]) AS YTD_Profit,
    CAST(
        SUM([Profit]) * 100.0 /
        NULLIF(SUM([Sales]), 0)
        AS DECIMAL(10,2)
    ) AS YTD_Profit_Margin,
    COUNT(DISTINCT [Order ID]) AS YTD_Orders
FROM dbo.vw_Orders_Stage
WHERE
    YEAR([Order Date]) IN (2025, 2026)
    AND MONTH([Order Date]) BETWEEN 1 AND 11
GROUP BY YEAR([Order Date])
ORDER BY Order_Year;
GO