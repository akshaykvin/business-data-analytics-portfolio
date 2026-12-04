# Business Insights & Recommendations

## Project: Retail Sales & Operations Performance Analysis

## 1. Executive Summary

The analysis examines retail sales, profitability, product performance, regional performance, discount patterns, shipping operations, returns and data quality using Microsoft Excel and SQL Server.

The dataset records total sales of approximately **2.33 million** and total profit of approximately **292,296.81**, with an overall profit margin of **12.56%**. However, performance varies across months, regions, product subcategories and discount levels.

The analysis also identified source-data inconsistencies involving Product IDs and Product Names. These limitations are documented and considered when interpreting product-level results.

## 2. Key Business Findings

### 2.1 Overall Business Performance

**Finding**

- Total sales: 2,326,534.35
- Total profit: 292,296.81
- Overall profit margin: 12.56%
- Total quantity sold: 38,654
- Distinct orders: 5,111
- Average order value: 455.20

**Business implication**

The dataset shows positive overall profitability, but the overall margin does not reveal differences in profitability across products, regions or individual reporting periods.

**Recommendation**

Monitor sales and profit together rather than using revenue as the only measure of business performance. Track profit margin and average order value alongside sales to identify growth that is not translating into proportionate profitability.

### 2.2 Year-to-Date Performance

**Finding**

The January–November comparison shows improved performance in 2026 compared with the same period in 2025.

| Metric | 2025 YTD | 2026 YTD |
|---|---:|---:|
| Sales | 516,431.30 | 660,392.50 |
| Profit | 64,738.90 | 87,270.52 |
| Profit margin | 12.54% | 13.21% |
| Distinct orders | 1,155 | 1,487 |

- Sales increased by **27.88%**.
- Profit increased by **34.80%**.
- Profit margin improved by **0.68 percentage points**.

**Business implication**

Profit grew faster than sales, while the profit margin also improved. This indicates stronger profitability in the 2026 January–November period compared with the equivalent 2025 period.

**Recommendation**

Continue monitoring sales growth alongside profit margin. Investigate which product, regional and discount-level patterns contributed to the improvement before attributing it to any particular business action.

### 2.3 Monthly Sales and Profitability Trends

**Finding**

- December 2025 recorded the highest monthly profit.
- July 2023 and January 2024 recorded negative monthly profit.
- All months in 2025 recorded positive profit.
- March 2026 recorded the highest monthly profit within 2026, while April 2026 recorded the lowest.
- November 2026 recorded sales of approximately 118,454.51, but its profit margin was only 8.18%.
- October 2025 recorded the highest monthly profit margin at 27.17%.

**Business implication**

Higher sales do not necessarily result in higher profitability. The November 2026 result illustrates why revenue and margin should be evaluated together.

**Recommendation**

Investigate periods with high sales but relatively low margins. Review product mix, discount levels and transaction profitability to identify possible reasons for weaker margins. Use monthly performance monitoring to identify unusual changes early.

### 2.4 Category and Subcategory Performance

**Finding**

The subcategory analysis identified substantial differences in profitability.

| Subcategory | Total Profit |
|---|---:|
| Copiers | 56,093.94 |
| Accessories | 41,936.64 |
| Paper | 34,511.51 |
| Tables | -17,753.21 |
| Bookcases | -3,632.07 |
| Supplies | -1,171.39 |

Copiers recorded the highest subcategory profit, while Tables recorded the largest subcategory loss.

**Business implication**

Product subcategories contribute differently to overall profitability. Strong sales or product demand alone may not indicate a financially attractive product category.

**Recommendation**

- Study the profitability patterns of high-performing subcategories such as Copiers.
- Review the cost, pricing and discount structure of loss-making subcategories, particularly Tables.
- Evaluate whether corrective pricing, discount controls or product-mix changes could improve profitability.
- Monitor sales and profit together when evaluating subcategory performance.

### 2.5 Regional Performance

**Finding**

| Region | Sales | Profit |
|---|---:|---:|
| West | 739,813.61 | 110,798.82 |
| East | 691,828.17 | 94,883.26 |
| Central | 503,170.67 | 39,865.31 |
| South | 391,721.91 | 46,749.43 |

- West recorded the highest sales and profit.
- East ranked second in both sales and profit.
- Central generated higher sales than South but lower profit.

**Business implication**

Regional sales volume does not necessarily translate into equivalent profit performance. Central's higher sales but lower profit compared with South warrants further investigation.

**Recommendation**

Compare regional product mix, discount patterns and profitability to identify factors behind the differences. Review Central's lower profit relative to its sales and investigate opportunities to improve its profit margin.

### 2.6 Product Performance and Loss-Making Products

**Finding**

The product analysis identified differences in profit contributions, including products with negative overall profit. However, the data-quality investigation identified **32 Product IDs associated with two distinct Product Names each**.

These inconsistencies affect 343 transaction records, representing:

- Sales: 97,934.61
- Profit: 13,328.83

The affected records account for approximately 3.36% of transaction rows, 4.21% of sales and 4.56% of profit.

**Business implication**

Product-level rankings and loss-making product analysis may be affected because the same Product ID can refer to different product names. Product-level conclusions therefore require caution.

**Recommendation**

- Obtain or establish an authoritative product master to validate Product ID–Product Name relationships.
- Retain the original transaction records until the correct mappings can be established.
- Continue grouping affected product results by both Product ID and Product Name to avoid incorrectly combining different product identities.
- Reassess product-level rankings after product master validation.

### 2.7 Discount and Profitability

**Finding**

- Orders with 0% discount recorded a profit margin of 29.56%.
- Orders with 20% discount recorded a profit margin of 11.77%.
- Discount levels of 30% and above each recorded negative aggregate profit.

**Business implication**

The analysis shows an association between higher discount levels and weaker profitability. However, this does not establish that discounts alone caused the losses. Product mix, cost structure, order characteristics and other factors may also influence profitability.

**Recommendation**

Review discount levels alongside product profitability and order characteristics. Establish appropriate discount controls, particularly for products and categories with consistently weak margins. Evaluate the profitability impact before expanding high-discount promotions.

### 2.8 Shipping Performance

**Finding**

The average order-to-ship duration was approximately **3.96 days**.

| Ship Mode | Average Shipping Days | Order-Line Records |
|---|---:|---:|
| Same Day | 0.04 | 547 |
| First Class | 2.18 | 1,548 |
| Second Class | 3.24 | 1,979 |
| Standard Class | 5.00 | 6,120 |

Standard Class accounted for approximately 60.04% of the shipping records.

**Business implication**

Standard Class represents the largest share of shipping activity and has the longest average order-to-ship duration among the listed shipping modes.

**Recommendation**

Monitor processing and shipping duration by ship mode. Review whether Standard Class orders can be processed more efficiently without compromising service levels or increasing operating costs. Track delays and investigate recurring bottlenecks.

### 2.9 Returns Analysis

**Finding**

- Distinct returned orders: 296
- Distinct orders not returned: 4,815
- Overall order return rate: 5.79%

The return analysis recorded the following category counts:

| Category | Returned Orders by Category |
|---|---:|
| Office Supplies | 234 |
| Furniture | 136 |
| Technology | 123 |

Category-level returned-order counts may overlap because a single returned order can contain products from multiple categories. Therefore, these counts should not be added together to calculate total returned orders.

The regional return counts were highest in West (189), followed by East (44), Central (39) and South (24).

**Business implication**

Returns are not distributed evenly across categories and regions. The category counts are transaction-level counts and can overlap because one order may contain products from multiple categories.

**Recommendation**

Investigate the products and transaction characteristics associated with returns, particularly in categories and regions with higher recorded counts. Review possible product information, quality, fulfilment and customer-expectation issues before deciding on corrective action.

## 3. Consolidated Business Recommendations

Based on the findings, the following actions are recommended:

1. **Strengthen profitability monitoring:** Track sales, profit and profit margin together at monthly, regional and product-subcategory levels.
2. **Review loss-making subcategories:** Investigate pricing, costs, discounting and product mix, with particular attention to Tables.
3. **Investigate regional profitability differences:** Examine why Central generates lower profit than South despite higher sales.
4. **Improve product master data quality:** Validate the 32 inconsistent Product IDs before relying on product-level rankings for operational decisions.
5. **Monitor discount effectiveness:** Evaluate discount levels against actual profitability rather than assuming higher discounts improve sales performance.
6. **Review shipping operations:** Monitor Standard Class processing duration and investigate opportunities to reduce avoidable delays.
7. **Investigate return patterns:** Examine products, categories and regions associated with returns to identify potential improvement areas.
8. **Use comparable reporting periods:** Apply consistent reporting cutoffs when comparing performance across years.

## 4. Data Limitations and Interpretation

The findings should be interpreted in the context of the source dataset and analysis scope.

- The primary SQL business performance analysis uses the full dataset available in the staging view, including records with Order Dates after 30 November 2026.
- The year-to-date comparison is separately scoped to January–November for 2025 and 2026.
- The source data contains future-dated order and shipping records that require verification.
- The product investigation identified 32 Product IDs associated with multiple distinct product names. An authoritative product master was not available to determine the correct mappings.
- Category-level and subcategory-level order counts can overlap because individual orders may contain multiple categories or subcategories.
- Discount-related patterns show associations and should not be interpreted as proof of causation.
- The dataset's recorded shipping and return fields are analysed as supplied; the analysis does not independently establish the underlying operational causes.

No source-data anomalies have been silently corrected or removed for the purpose of presenting these findings.

## 5. Conclusion

The analysis demonstrates that retail performance should be evaluated through a combination of sales, profitability, product, regional and operational indicators.

Although the dataset shows positive overall profitability and improved January–November performance in 2026, differences across subcategories, regions, months, shipping modes and return patterns highlight areas requiring further investigation.

The project also demonstrates the importance of data quality in business analysis. Documenting product mapping inconsistencies and reporting-scope limitations helps ensure that recommendations are based on evidence rather than unsupported assumptions.

The findings provide a foundation for further analysis using Python and Microsoft Power BI as the project progresses.
