# Financial Reconciliation & Payment Analytics – Insights

## Day 1 – Data Exploration & Financial Data Quality

### 1. Dataset Overview

Five financial datasets were successfully imported and analyzed
using DuckDB.

| Dataset | Records | Columns |
|---|---:|---:|
| Main Checking Account | 877 | 7 |
| Secondary Checking Account | 48 | 7 |
| Credit Card Account | 133 | 7 |
| Gusto Payroll | 92 | 7 |
| Gusto Payroll BC | 266 | 15 |
| **Total** | **1,416** | **43** |

- The datasets contain 1,058 financial account transactions
  and 358 payroll records.
- The overall analysis period spans January 2022 to December 2023.
- Main Checking contains daily transactions across all 730 days.
- All three financial accounts contain activity across 24 months.

### 2. Data Quality Assessment

| Validation Metric | Result |
|---|---:|
| Total Records | 1,416 |
| Missing Values | 0 |
| Fully Duplicated Records | 0 |
| Invalid Dates | 0 |
| Repeated Account-Level Transaction IDs | 0 |
| Repeated Employee-Date Combinations | 0 |
| Basic Amount Exceptions | 0 |
| Records Passing Basic Checks | 1,416 |
| Basic Data Quality Score | 100% |

All five datasets passed the defined basic data quality checks.
No record removal or missing value treatment was required.

Transaction identifiers are unique within each financial account,
while employee ID and payroll date combinations are unique within
each payroll dataset.

### 3. Financial Transaction Analysis

| Financial Metric | Amount |
|---|---:|
| Sales Revenue | 582,807 |
| Operating Expenses | 26,208 |
| Cost of Goods Sold | 16,991 |
| Main Checking Net Movement | 539,608 |
| Secondary Checking Transfers | 110,617 |
| Secondary Checking Payroll | 97,811 |
| Secondary Checking Net Movement | 12,806 |
| Credit Card Purchases | 36,797 |
| Credit Card Payments | 15,146 |
| Credit Card Purchase-Payment Difference | 21,651 |

#### Key Findings

- Sales Revenue accounts for 83.24% of Main Checking transactions.
- Secondary Checking contains 24 transfers and 24 payroll transactions.
- Payroll expenditures represent approximately 88.42% of incoming
  Secondary Checking transfers.
- Credit card payments represent approximately 41.16% of purchases.
- Marketing is the largest credit card purchase category, totaling 10,030.
- All account transactions contain positive amounts, with transaction
  direction represented through Credit and Debit classifications.
- No negative account balances were identified.

### 4. Payroll Analysis

| Metric | Gusto Payroll | Gusto Payroll BC |
|---|---:|---:|
| Payroll Records | 92 | 266 |
| Unique Payees | 4 | 6 |
| Unique Roles | 3 | 5 |
| Payroll Dates | 23 | 52 |
| Repeated Employee-Date Records | 0 | 0 |

#### Gusto Payroll

- Total recorded compensation: 159,854.
- Employee compensation: 132,001.
- Contractor compensation: 27,853.
- Average payroll payment: 1,737.54.
- Baristas represent the largest compensation category at 81,246.
- No zero or negative payroll payments were identified.

#### Gusto Payroll BC

- Total gross payroll: 395,511.62.
- Total net payroll: 306,005.64.
- Gross-to-net difference: 89,505.98.
- Net payroll represents approximately 77.37% of gross payroll.
- Baristas represent the largest gross compensation category
  at 133,720.57.
- No negative payroll deductions, employer contributions,
  tips, or reimbursements were identified.

### 5. Preliminary Reconciliation Observations

- Secondary Checking contains incoming transfers of 110,617,
  but Main Checking has no explicitly classified Transfer category.
- Credit card purchases exceed recorded payments by 21,651.
- Secondary Checking payroll expenditures differ from the
  compensation totals recorded in both payroll datasets.
- Account running balances and opening balances require
  independent validation.
- These differences represent preliminary reconciliation
  observations rather than confirmed financial exceptions.

### 6. Business Recommendations

- Implement recurring financial data quality and duplicate checks.
- Reconcile inter-account transfers using dates, amounts,
  and transaction descriptions.
- Validate credit card payments against bank disbursements.
- Prevent double counting of internal transfers and credit card payments.
- Separate employee and contractor compensation during payroll reporting.
- Use fixed-precision DECIMAL calculations for financial reconciliation.
- Validate gross-to-net payroll calculations against applicable
  deductions and adjustments.

### 7. Dataset Limitations

- General ledger and payment processor settlement records are unavailable.
- Currency information is not explicitly provided.
- Shared reconciliation identifiers have not been established.
- The two payroll datasets have different employee identifier formats
  and payment frequencies.
- Basic data quality checks do not establish complete financial accuracy.

### 8. Conclusion

Day 1 successfully analyzed 1,416 records across five financial
datasets using 15 SQL queries.

All records achieved a 100% basic data quality score, with no
missing values, fully duplicated records, invalid dates, or
basic amount exceptions.

The analysis established a reliable foundation for financial
performance analysis, cash flow reporting, bank reconciliation,
payroll validation, and financial control assessment.

**Day 1 Status: Completed**

## Day 2 – Financial Performance & Cash Flow Analytics

### 1. Revenue Performance Analysis

- Total sales revenue across 2022 and 2023 amounted to **582,807**.
- Annual revenue was **291,565 in 2022** and **291,242 in 2023**, representing a marginal year-over-year decline of **0.11%**.
- Both years recorded 365 revenue-generating days, demonstrating consistent daily sales activity.
- Average daily revenue remained stable at 798.81 in 2022 and 797.92 in 2023.
- Daily revenue volatility decreased from 209.02 to 200.20, indicating improved revenue consistency.

### 2. Monthly Revenue Trends

- October 2022 recorded the highest monthly revenue of **30,424**.
- June 2022 recorded the lowest monthly revenue of **17,820**.
- July 2022 achieved the highest month-over-month revenue growth of **30.37%**.
- March 2022 experienced the largest monthly revenue decline of **27.87%**.
- Across 23 month-over-month comparisons, nine months experienced growth and 14 experienced declines.
- November 10, 2023, recorded the highest single-day revenue of **1,199**.

Despite monthly fluctuations, annual revenue remained relatively stable across both years.

### 3. Profitability and Expense Analysis

| Financial Metric | 2022 | 2023 |
|---|---:|---:|
| Sales Revenue | 291,565 | 291,242 |
| Cost of Goods Sold | 9,214 | 7,777 |
| Operating Expenses | 13,828 | 12,380 |
| Recorded Gross Profit | 282,351 | 283,465 |
| Recorded Gross Margin | 96.84% | 97.33% |
| Recorded Operating Surplus | 268,523 | 271,085 |

- COGS decreased by **15.60%** in 2023.
- Operating expenses decreased by **10.47%**.
- Recorded gross profit increased by 1,114 despite a marginal revenue decline.
- Gross profit margin improved by 0.49 percentage points.
- Recorded operating surplus increased by approximately **0.95%**, reflecting improved expense efficiency.
- Combined recorded gross profit reached 565,816, with an overall gross margin of 97.08%.

These profitability indicators are limited to revenue and expenses recorded in the Main Checking account.

### 4. Credit Card Spending Analysis

Total credit card purchases amounted to **36,797**, distributed across four spending categories.

| Category | Total Spending | Spending Share |
|---|---:|---:|
| Marketing | 10,030 | 27.26% |
| Other | 10,017 | 27.22% |
| Utilities | 9,879 | 26.85% |
| Supplies | 6,871 | 18.67% |

- Marketing represented the largest spending category.
- Marketing, Other and Utilities collectively accounted for 81.33% of total credit card purchases.
- Supplies recorded the lowest total spending but the highest average purchase amount of 381.72.
- Annual credit card purchases increased from 17,683 in 2022 to 19,114 in 2023, representing an increase of 8.09%.

### 5. Credit Card Payment Performance

- Total recorded credit card payments amounted to 15,146 against purchases of 36,797.
- The cumulative purchase-payment difference reached **21,651**.
- Overall payment coverage was approximately **41.16%**.
- Annual payment coverage declined from 42.09% in 2022 to 40.30% in 2023.
- The annual purchase-payment difference increased from 10,240 to 11,411.

The increasing difference between purchases and payments highlights the need for additional credit card reconciliation and liability monitoring.

### 6. Main Checking Cash Flow Analysis

- Main Checking generated positive net cash flow throughout all 24 months.
- Annual net cash flow increased from 268,523 in 2022 to 271,085 in 2023.
- Combined net cash flow amounted to **539,608**.
- The lowest monthly net cash flow was 14,997, demonstrating consistently positive recorded cash movement.

However, the recorded cash flow should not be interpreted as consolidated business cash flow because corresponding inter-account transfers require further reconciliation.

### 7. Secondary Checking and Payroll Funding

| Financial Metric | 2022 | 2023 |
|---|---:|---:|
| Incoming Transfers | 53,829 | 56,788 |
| Payroll Outflows | 47,293 | 50,518 |
| Funding Surplus | 6,536 | 6,270 |
| Payroll Funding Coverage | 113.82% | 112.41% |

- Total incoming transfers amounted to 110,617.
- Total recorded payroll outflows amounted to 97,811.
- Cumulative funding surplus reached **12,806**.
- Overall payroll funding coverage was approximately **113.09%**.
- All 24 months recorded positive funding surpluses.
- Although payroll funding remained sufficient at the monthly aggregate level, annual funding coverage declined slightly in 2023.

### 8. Annual Payroll Performance

- Gusto Payroll recorded 92 payroll transactions with total compensation of **159,854**.
- Annual compensation increased from 76,488 in 2022 to 83,366 in 2023, representing approximately 8.99% growth.
- Gusto Payroll BC recorded 266 payroll transactions.
- Total gross pay amounted to 395,511.62, while total net pay amounted to 306,005.64.
- The combined gross-to-net difference was 89,505.98.

Both payroll datasets were analyzed independently to avoid unsupported consolidation or duplicate payroll recognition.

### 9. Business Recommendations

- Investigate monthly revenue fluctuations to identify recurring seasonal patterns.
- Maintain expense optimization strategies that contributed to improved recorded profitability in 2023.
- Implement monthly credit card purchase and payment reconciliation controls.
- Investigate the growing difference between credit card purchases and recorded payments.
- Validate inter-account transfers against corresponding Main Checking transactions.
- Reconcile payroll provider records with bank-level payroll disbursements.
- Establish automated financial monitoring for revenue declines, expense increases, payment coverage and reconciliation exceptions.

### 10. Analytical Limitations

- Recorded gross profit and operating surplus do not represent complete company-wide profitability.
- Cumulative net cash flow excludes opening account balances.
- Credit card purchase-payment differences do not independently establish outstanding or overdue liabilities.
- Monthly payroll funding coverage does not confirm sufficient funds at every payroll processing date.
- Currency compatibility and business relationships between the two payroll datasets require further validation.
- Financial metrics across different accounts should not be consolidated until inter-account transactions and potential duplicate expenses are reconciled.

### Day 2 Conclusion

Day 2 successfully completed 15 SQL queries covering revenue performance, expense efficiency, profitability, credit card activity, cash flow and payroll funding.

The analysis revealed stable annual revenue, improved recorded gross margins, reduced operating expenses and consistently positive Main Checking cash flow. However, increasing credit card purchase-payment differences and potential cross-account reconciliation gaps require further investigation.

These findings establish the foundation for Day 3, which will focus on bank account reconciliation, credit card payment matching and financial discrepancy identification.