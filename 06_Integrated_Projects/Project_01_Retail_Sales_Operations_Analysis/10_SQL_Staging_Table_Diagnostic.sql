-- Objective: Identify the current database and locate
-- the project staging table.

SELECT DB_NAME() AS Current_Database;

SELECT
    TABLE_SCHEMA,
    TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_NAME = 'Orders_Staging';