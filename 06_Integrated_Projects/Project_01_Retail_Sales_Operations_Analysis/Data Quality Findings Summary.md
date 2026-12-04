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


