# Retail Sales & Profitability Analysis

## Data Quality Findings Summary

### Project Overview

This document records the data quality checks, validation results, identified anomalies and investigation findings from the Superstore retail dataset.

**Database:** SuperstoreDB  
**SQL Environment:** Microsoft SQL Server  
**Primary Data Source:** Superstore Excel Workbook  
**Total Transaction Records:** 10,194  
**Unique Row IDs:** 10,194  
**Unique Orders:** 5,111  

### Purpose

To assess the reliability and consistency of the dataset before conducting business and profitability analysis using SQL.

### 1. Customer Data Consistency

#### 1.1 Missing Customer ID

- Total records with blank Customer ID: 1
- Affected Row ID: 608
- Customer Name: Thomas Seio
- Order ID: US-2023-160262

**Investigation Result:**

The Customer ID was blank in both the original Excel Orders sheet and the SQL staging view. The other two transaction rows belonging to the same order contained Customer ID TS-21205.

**Conclusion:** Confirmed source-data issue. The original value was retained without modification.

#### 1.2 Customer ID and Customer Name Mapping

**Check:** Whether a single Customer ID is associated with multiple customer names.

**Result:** No conflicting customer names were identified.

#### 1.3 Customer Name and Customer ID Mapping

**Check:** Whether a single customer name is associated with multiple Customer IDs.

**Finding:**

The customer name Harry Olson was associated with five Customer IDs:

- HO-15230
- HO-15231
- HO-15232
- HO-15233
- HO-15234

Each Customer ID appeared in two transaction rows across two distinct orders.

**Further Investigation:**

- Four Customer IDs appeared together in two separate orders with identical product and transaction values.
- The fifth Customer ID had the same product and transaction values in two orders dated three years apart.
- The two four-customer orders also shared the same order-level sales, profit, quantity, segment, region and shipping mode.

**Conclusion:** A potential repeated transaction and customer-mapping anomaly was identified. The available data does not establish its cause.

No Customer IDs were merged, and no source records were modified.

### 2. Data Integrity and Validation

#### 2.1 Record and Identifier Validation

- Total transaction rows: 10,194
- Unique Row IDs: 10,194
- Unique Order IDs: 5,111
- Row IDs were sequential, with no missing values in the 1–10,194 range.

**Conclusion:** No duplicate Row IDs or missing Row ID sequences were identified.

#### 2.2 Date Validation

- No records had a Ship Date earlier than the Order Date.
- 523 records had the same Order Date and Ship Date.
- 9,671 records had a later Ship Date.

**Conclusion:** No invalid chronological relationships between Order Date and Ship Date were identified. However, separate reporting-cutoff checks identified records dated after 30 November 2026, as documented in Section 2.2.1.

#### 2.2.1 Reporting Cutoff and After-Cutoff Records

**Reporting Cutoff:** 30 November 2026

The following records contain dates beyond the defined reporting cutoff:

| Data Quality Check | Transaction Rows | Distinct Orders |
|---|---:|---:|
| Order Dates after 30 November 2026 | 482 | 236 |
| Ship Dates after 30 November 2026 | 531 | 261 |
| Returned orders with Order Dates after the cutoff | 45 | 18 |

**Investigation Result:**

- These records were identified using the reporting cutoff of 30 November 2026.
- The after-cutoff Order Date records include both returned and non-returned orders.
- The returned-order subset contains 45 transaction rows across 18 distinct orders.
- These counts may overlap and should not be added together.

**Conclusion:** Records dated after the reporting cutoff were identified and retained in the original dataset. They were not automatically excluded or modified. Their validity requires source verification before being treated as completed-period business activity.

#### 2.3 Numeric Value Validation

The following business-rule checks were performed:

- Sales values greater than zero.
- Quantity values greater than zero.
- Discount values between 0 and 0.80.

**Result:** No violations of these numeric boundaries were identified.

#### 2.4 Return Status Validation

- Return Status contained only Yes and No values.
- Returned orders: 296
- Total distinct orders: 5,111
- Returned order percentage: 5.79%

**Conclusion:** No unexpected Return Status values were identified.

### 3. Product and Transaction Consistency

#### 3.1 Product ID and Product Name Mapping

**Check:** Whether individual Product IDs are consistently associated with product names.

**Finding:**

- 32 Product IDs were associated with two distinct product names.
- Category and Subcategory mappings were consistent.

**Conclusion:** Product naming inconsistencies were identified. Product ID and Product Name should be considered together when interpreting product-level results.

#### 3.2 Repeated Order and Product Combinations

**Check:** Identification of repeated Order ID and Product ID combinations.

**Finding:**

- 11 combinations appeared more than once.
- 9 combinations had differences in transaction values.
- 2 combinations had identical business-field values apart from Row ID.

#### 3.3 Exact Duplicate Transaction Investigation

**Finding:**

- 2 exact duplicate groups were identified.
- 4 transaction rows were involved.
- 2 excess duplicate rows were identified.

**Conclusion:** Repeated transaction combinations were investigated rather than automatically deleted. All original records were retained to preserve data integrity.

### 4. Data Completeness and Text Validation

#### 4.1 Missing Value Assessment

- One blank Customer ID was identified.
- 211 records had missing Postal Code values.
- Among the 14 text columns examined for blank strings, only one blank Customer ID was identified. Postal Code also contained 211 NULL values.

#### 4.2 Text Formatting Validation

The following checks were performed:

- Leading and trailing ordinary spaces.
- Case inconsistencies in selected categorical fields.
- Tab, line-feed and carriage-return characters in selected text columns.

**Result:** No inconsistencies were identified in the fields examined.

#### 4.3 Additional Imported Column Assessment

- The imported worksheet contained an additional column, F26.
- Eight non-empty values were identified in this column.
- These values were inspected and treated as additional report artefacts rather than transaction fields.
- The SQL staging view excludes F26.

**Conclusion:** The identified missing values and additional imported column were assessed without modifying the original dataset.

### 5. Overall Data Quality Assessment

#### 5.1 Summary of Findings

The data quality assessment identified the following:

- One missing Customer ID.
- 211 missing Postal Code values.
- 32 Product IDs associated with multiple product names.
- 11 repeated Order ID and Product ID combinations.
- 2 exact duplicate groups involving 4 transaction rows.
- A potential customer-mapping and repeated transaction anomaly involving Harry Olson.
- No violations of the tested numeric business rules.
- No invalid chronological relationships between Order Date and Ship Date.

#### 5.2 Data Handling Decisions

- Original transaction records were retained.
- No missing Customer IDs were automatically populated.
- No Customer IDs were merged.
- No transaction records were automatically deleted.
- The staging view was used for structured data inspection and analysis.

#### 5.3 Final Assessment

The dataset was subjected to multiple data quality and consistency checks before business analysis.

Identified anomalies were investigated and documented. The findings should be considered when interpreting customer-level and product-level results.

The assessment supports further analytical use of the dataset while acknowledging the identified data limitations.

### 6. SQL Import Correction and Final Validation

#### 6.1 Postal Code Import Issue and Correction

During the initial SQL import from the analysed Excel workbook, 211 Postal Code values were imported as NULL because the import process inferred an unsuitable data type for the column. This affected alphanumeric postal codes and postal codes containing leading zeros.

To correct this issue, a CSV file was prepared with Postal Code values retained as text and imported into `dbo.Orders_Staging`.

The staging table validation confirmed:

- Total records: 10,194
- Missing Postal Codes: 0
- Longest Product Name: 127 characters
- Invalid date conversions: 0
- Invalid numeric conversions: 0

The staging data passed the tested conversion and completeness checks.

#### 6.2 Corrected Table Reload

After validating the staging data, the records were transferred to `dbo.Orders_Corrected` using explicit data conversions and a transaction-based reload process.

The final validation produced the following results:

| Validation Metric | Result |
|---|---:|
| Total Records | 10,194 |
| Unique Row IDs | 10,194 |
| Missing Postal Codes | 0 |
| Total Sales | 2,326,534.3543 |
| Total Profit | 292,296.8146 |
| First Order Date | 2023-01-03 |
| Last Order Date | 2026-12-30 |

The corrected table contains one complete copy of the dataset, with no duplicate Row IDs or missing Postal Codes.

#### 6.3 Staging View Validation

The view `dbo.vw_Orders_Stage` was updated to retrieve data from `dbo.Orders_Corrected`.

The view validation returned:

- Total records: 10,194
- Unique Row IDs: 10,194
- Missing Postal Codes: 0
- Total Sales: 2,326,534.3543
- Total Profit: 292,296.8146

The view results matched the corrected table, confirming that the view references the corrected dataset successfully.

#### 6.4 Original Table and Backup Preservation

The record counts of the project tables were checked after the correction process.

| Table | Total Records |
|---|---:|
| Original Table (`dbo.[Orders$]`) | 10,194 |
| Backup Table (`dbo.Orders_Import_Backup_20261209`) | 40,776 |
| Staging Table (`dbo.Orders_Staging`) | 10,194 |
| Corrected Table (`dbo.Orders_Corrected`) | 10,194 |

The original table retained its initial 10,194 records and was not modified during the correction process. The staging and corrected tables also contain 10,194 records each.

#### 6.5 Backup Table Duplication Finding

Further validation identified an issue in `dbo.Orders_Import_Backup_20261209`.

The backup table contains:

- Total records: 40,776
- Unique Row IDs: 10,194
- Missing Postal Codes: 844
- Occurrences per Row ID: 4

Each original Row ID appears four times in the backup table. The 844 missing Postal Code values correspond to the original 211 missing values repeated four times.

The backup table was retained without modification and was not used as the source for the corrected data reload.

This finding is documented as a backup-table duplication issue and should be considered if the backup is used in any future analysis.

#### 6.6 Final SQL Validation Summary

The SQL correction and validation process established the following:

- The original table was preserved with its initial records.
- The staging table contains 10,194 records with no missing Postal Codes.
- The corrected table contains 10,194 records and 10,194 unique Row IDs.
- The corrected table's sales and profit totals match the validated project dataset.
- The staging view returns results consistent with the corrected table.
- The backup table contains four copies of each Row ID and retains the original Postal Code completeness issue.
- The database-object dependency check did not identify recorded SQL object dependencies on the original table. This check does not cover external files or application-level dependencies.

**Final Assessment:** The corrected SQL dataset and staging view passed the final record-count, Row ID uniqueness, Postal Code completeness, and financial-total validations. The original table and backup were preserved, and the backup-table duplication issue was documented rather than modified.
