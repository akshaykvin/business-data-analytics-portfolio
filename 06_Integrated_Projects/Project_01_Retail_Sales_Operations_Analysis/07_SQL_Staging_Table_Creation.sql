USE SuperstoreDB;
GO

CREATE TABLE dbo.Orders_Staging
(
    [Row ID] NVARCHAR(50),
    [Order ID] NVARCHAR(100),
    [Order Date] NVARCHAR(50),
    [Ship Date] NVARCHAR(50),
    [Ship Mode] NVARCHAR(100),
    [Customer ID] NVARCHAR(100),
    [Customer Name] NVARCHAR(200),
    [Segment] NVARCHAR(100),
    [Country/Region] NVARCHAR(200),
    [City] NVARCHAR(200),        
    [State/Province] NVARCHAR(200),
    [Postal Code] NVARCHAR(40),
    [Region] NVARCHAR(100),
    [Product ID] NVARCHAR(100),
    [Category] NVARCHAR(100),
    [Sub-Category] NVARCHAR(100),
    [Product Name] NVARCHAR(1000),
    [Sales] NVARCHAR(50),
    [Quantity] NVARCHAR(50),
    [Discount] NVARCHAR(50),
    [Profit] NVARCHAR(50),
    [Order Year] NVARCHAR(50),
    [Order Month] NVARCHAR(50),
    [Shipping Days] NVARCHAR(50),
    [Return Status] NVARCHAR(20)
);
GO