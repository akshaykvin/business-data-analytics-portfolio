
USE SuperstoreDB;
GO

/*==============================================================
  SQL OPERATIONAL PERFORMANCE ANALYSIS
 ==============================================================*/

/*--------------------------------------------------------------
  QUERY 1: Shipping Performance by Ship Mode

  Objective:
  Evaluate average shipping duration and shipping activity
  across different shipping modes.

  Key Metrics:
  - Average Shipping Days
  - Order-Line Records
  - Distinct Orders
  - Records with Missing Shipping Days
--------------------------------------------------------------*/

SELECT
    [Ship Mode],
    COUNT(*) AS Order_Line_Records,
    COUNT(DISTINCT [Order ID]) AS Distinct_Orders,
    COUNT(*) - COUNT([Shipping Days]) AS Missing_Shipping_Days,
    CAST(
        AVG(CAST([Shipping Days] AS DECIMAL(10,4)))
        AS DECIMAL(10,2)
    ) AS Average_Shipping_Days

FROM dbo.vw_Orders_Stage

GROUP BY
    [Ship Mode]

ORDER BY
    CASE [Ship Mode]
        WHEN 'Same Day' THEN 1
        WHEN 'First Class' THEN 2
        WHEN 'Second Class' THEN 3
        WHEN 'Standard Class' THEN 4
        ELSE 5
    END;


/*--------------------------------------------------------------
  QUERY 2: Shipping Duration Distribution

  Objective:
  Examine the distribution of order-to-ship duration and
  identify how frequently records fall into different
  shipping-duration ranges.
--------------------------------------------------------------*/

SELECT
    CASE
        WHEN [Shipping Days] = 0 THEN 'Same Day (0 Days)'
        WHEN [Shipping Days] BETWEEN 1 AND 2 THEN '1-2 Days'
        WHEN [Shipping Days] BETWEEN 3 AND 4 THEN '3-4 Days'
        WHEN [Shipping Days] BETWEEN 5 AND 7 THEN '5-7 Days'
        WHEN [Shipping Days] > 7 THEN 'Above 7 Days'
        ELSE 'Missing / Invalid'
    END AS Shipping_Duration_Band,

    COUNT(*) AS Order_Line_Records,

    COUNT(DISTINCT [Order ID]) AS Distinct_Orders,

    CAST(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER ()
        AS DECIMAL(5,2)
    ) AS Percentage_of_Records

FROM dbo.vw_Orders_Stage

GROUP BY
    CASE
        WHEN [Shipping Days] = 0 THEN 'Same Day (0 Days)'
        WHEN [Shipping Days] BETWEEN 1 AND 2 THEN '1-2 Days'
        WHEN [Shipping Days] BETWEEN 3 AND 4 THEN '3-4 Days'
        WHEN [Shipping Days] BETWEEN 5 AND 7 THEN '5-7 Days'
        WHEN [Shipping Days] > 7 THEN 'Above 7 Days'
        ELSE 'Missing / Invalid'
    END

ORDER BY
    CASE
        WHEN MIN([Shipping Days]) = 0 THEN 1
        WHEN MIN([Shipping Days]) BETWEEN 1 AND 2 THEN 2
        WHEN MIN([Shipping Days]) BETWEEN 3 AND 4 THEN 3
        WHEN MIN([Shipping Days]) BETWEEN 5 AND 7 THEN 4
        ELSE 5
    END;


/*--------------------------------------------------------------
  QUERY 3: Returns Analysis by Region

  Objective:
  Compare returned orders and overall order volume across
  regions to identify regional return patterns.
--------------------------------------------------------------*/

SELECT
    [Region],

    COUNT(DISTINCT [Order ID]) AS Total_Orders,

    COUNT(DISTINCT
        CASE
            WHEN [Return Status] = 'Yes'
            THEN [Order ID]
        END
    ) AS Returned_Orders,

    COUNT(DISTINCT
        CASE
            WHEN [Return Status] = 'No'
            THEN [Order ID]
        END
    ) AS Non_Returned_Orders,

    CAST(
        COUNT(DISTINCT
            CASE
                WHEN [Return Status] = 'Yes'
                THEN [Order ID]
            END
        ) * 100.0 /
        NULLIF(COUNT(DISTINCT [Order ID]), 0)
        AS DECIMAL(5,2)
    ) AS Return_Rate_Percentage

FROM dbo.vw_Orders_Stage

GROUP BY
    [Region]

ORDER BY
    [Region];


/*--------------------------------------------------------------
  QUERY 4: Returns Analysis by Category

  Objective:
  Examine returned-order activity across product categories
  and compare category-level return rates.

  Note:
  An order may contain products from multiple categories.
  Therefore, category-level order counts can overlap.
--------------------------------------------------------------*/

SELECT
    [Category],

    COUNT(DISTINCT [Order ID]) AS Total_Orders,

    COUNT(DISTINCT
        CASE
            WHEN [Return Status] = 'Yes'
            THEN [Order ID]
        END
    ) AS Returned_Orders,

    CAST(
        COUNT(DISTINCT
            CASE
                WHEN [Return Status] = 'Yes'
                THEN [Order ID]
            END
        ) * 100.0 /
        NULLIF(COUNT(DISTINCT [Order ID]), 0)
        AS DECIMAL(5,2)
    ) AS Return_Rate_Percentage

FROM dbo.vw_Orders_Stage

GROUP BY
    [Category]

ORDER BY
    [Category];


/*==============================================================
  OPERATIONAL ANALYSIS — VALIDATION SUMMARY

  1. Shipping performance by ship mode was reconciled
     with the Excel workbook.

  2. Shipping duration distribution covered all 10,194
     transaction records.

  3. Regional returned-order counts matched Excel:
     West - 189
     East - 44
     Central - 39
     South - 24

  4. Category-level returned-order counts matched Excel:
     Office Supplies - 234
     Furniture - 136
     Technology - 123

  5. Category-level returned-order counts overlap because
     an order may contain products from multiple categories.
     Therefore, category counts must not be added to derive
     the overall number of returned orders.

  Reporting scope:
  Analysis uses the full dataset available in
  dbo.vw_Orders_Stage. Records dated after
  30 November 2026 are retained.

==============================================================*/
