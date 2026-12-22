# Retail Sales & Operations Performance Analysis

## 1. Project Overview

An integrated business analytics project focused on analysing retail sales performance, profitability and operational performance using data-driven techniques.


The project uses the Superstore retail dataset to investigate business performance and identify areas requiring operational attention.

## 2. Business Problem

Retail businesses need to understand sales trends, product performance, profitability and operational indicators to make informed business decisions.

This project examines these areas to identify performance patterns, potential inefficiencies and opportunities for improvement.

## 3. Project Objectives

- Analyse overall sales and profitability performance.
- Identify top-performing products and categories.
- Evaluate regional sales and profit trends.
- Examine monthly and annual performance patterns.
- Assess discount-related profitability.
- Investigate data quality and operational indicators.
- Develop evidence-based business insights and recommendations.

## 4. Tools and Technologies

**Completed work:**
- Microsoft Excel – Data analysis, KPI calculations and dashboard development.
- Microsoft SQL Server – Data validation, data quality investigation and business analysis.

**Planned work:**
- Python – Further data analysis and exploration.
- Microsoft Power BI – Additional business intelligence dashboard development.

## 5. Project Methodology

1. Dataset identification and understanding.
2. Data inspection and quality assessment.
3. Data validation and consistency investigation.
4. Sales and profitability analysis.
5. Product, category and regional performance analysis.
6. Operational performance investigation.
7. Dashboard development and interpretation.
8. Documentation of findings and business insights.

## 6. Project Status

**Completed:**
- Excel-based retail sales and operations analysis.
- KPI calculations and dashboard development.
- SQL Server database setup and initial data inspection.
- SQL data quality assessment and validation.
- Customer ID and Customer Name consistency investigation.
- SQL-based business performance and operational performance analysis.
- SQL data quality investigation, staging, corrected data import and validation.
- Completion and upload of all 10 numbered SQL scripts (01–10).
- Data quality findings documentation.
- Consolidation of business insights and recommendations.

**In progress:**
- Final project documentation and review.

**Planned:**
- Python-based analysis.
- Microsoft Power BI dashboard development.

## 7. Project Deliverables

| Deliverable | Status |
|---|---|
| Excel analysis and dashboard | Completed |
| SQL database setup and scripts (01–10) | Completed |
| Data quality investigation | Completed |
| Data quality findings summary | Completed |
| Python analysis | Planned |
| Power BI dashboard | Planned |
| Final consolidated business recommendations | Completed |
| Operational Performance Analysis (SQL) | Completed |

- **Excel Analysis Workbook:** [Retail_Sales_Operations_Analysis.xlsx](./Retail_Sales_Operations_Analysis.xlsx)
- **SQL Scripts (01–10):**
  - [01 – Database Setup and Initial Data Inspection](./01_Database_Setup_and_Initial_Data_Inspection.sql)
  - [02 – Data Quality Assessment and Validation](./02_Data_Quality_Assessment_and_Validation.sql)
  - [03 – Customer ID and Name Consistency Investigation](./03_Customer_ID_and_Name_Consistency_Investigation.sql)
  - [04 – Business Performance and Profitability Analysis](./04_Business_Performance_and_Profitability_Analysis.sql)
  - [05 – Operational Performance Analysis](./05_Operational_Performance_Analysis.sql)
  - [06 – Data Quality Investigation and Correction](./06_SQL_Data_Quality_Investigation_and_Correction.sql)
  - [07 – Staging Table Creation](./07_SQL_Staging_Table_Creation.sql)
  - [08 – Staging Data Validation](./08_SQL_Staging_Data_Validation.sql)
  - [09 – Corrected Data Import and Validation](./09_SQL_Corrected_Data_Import_and_Validation.sql)
  - [10 – Staging Table Diagnostic](./10_SQL_Staging_Table_Diagnostic.sql)

## 8. Data Source

Superstore retail dataset, originally provided in Excel format and used for data inspection, quality assessment, business performance analysis and operational analysis.

## 9. Project Approach

The project follows an evidence-based approach. Identified data anomalies are investigated and documented rather than automatically modified or removed. Business findings are interpreted in the context of the dataset's limitations.

## 10. Reporting Scope and Data Limitations

- The primary SQL business performance analysis uses the full dataset available in the staging view, including records with Order Dates after 30 November 2026.
- The Excel–SQL year-to-date reconciliation is separately scoped to January-November for 2025 and 2026.
- The product data quality investigation identified 32 Product IDs associated with multiple distinct Product Names, affecting 343 transaction records.
- Product-level results are interpreted with caution because the source dataset does not provide an authoritative product master to validate these mappings.
- Identified source-data anomalies are documented rather than silently corrected or removed.
