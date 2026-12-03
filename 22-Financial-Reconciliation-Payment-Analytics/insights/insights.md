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


---

# Day 3 – Bank & Credit Card Reconciliation

## Objective

Perform transaction-level financial reconciliation across checking
and credit card accounts, validate running balances, identify
potential duplicate transactions, evaluate inter-account transfers,
and investigate unmatched credit card payments.

## 1. Account-Level Reconciliation

| Account | Transactions | Credits | Debits | Net Activity |
|---|---:|---:|---:|---:|
| Main Checking | 877 | 582,807 | 43,199 | 539,608 |
| Secondary Checking | 48 | 110,617 | 97,811 | 12,806 |
| Credit Card | 133 | 15,146 | 36,797 | 21,651 |

Key Findings:

- A total of 1,058 financial transactions were analyzed.
- Main Checking recorded positive net cash activity of 539,608.
- Secondary Checking recorded a funding surplus of 12,806.
- Credit card purchases exceeded payments by 21,651.
- Credit card net activity represents an increase in outstanding
  liability rather than positive cash flow.

## 2. Opening and Closing Balance Validation

| Account | Inferred Opening | Expected Closing | Recorded Closing | Difference |
|---|---:|---:|---:|---:|
| Main Checking | 15,000 | 554,608 | 554,608 | 0 |
| Secondary Checking | 2,000 | 14,806 | 14,806 | 0 |
| Credit Card | 0 | 21,651 | 21,651 | 0 |

Key Findings:

- All three accounts achieved exact closing balance reconciliation.
- No differences were identified between expected and recorded
  closing balances.
- The results demonstrate internal mathematical consistency
  between transaction activity and recorded balances.
- Opening balances were inferred from the first recorded
  transaction rather than independently verified.

## 3. Transaction-Level Running Balance Validation

| Account | Validated | Matched | Mismatched | Reconciliation Rate |
|---|---:|---:|---:|---:|
| Main Checking | 876 | 876 | 0 | 100% |
| Secondary Checking | 47 | 47 | 0 | 100% |
| Credit Card | 132 | 132 | 0 | 100% |
| Overall | 1,055 | 1,055 | 0 | 100% |

Key Findings:

- All 1,055 eligible transactions passed running balance validation.
- Three opening transactions were excluded because independently
  verified preceding balances were unavailable.
- No running balance discrepancies were identified.
- The total absolute balance difference was zero.
- Transaction ordering by date and transaction ID produced
  consistent running balances across all accounts.

## 4. Duplicate Transaction and Identifier Validation

- No cross-account transaction ID overlaps were returned.
- No potential duplicate transaction groups were identified
  using the selected matching attributes.
- No detailed running balance exceptions were returned.
- These findings support transaction-level data integrity
  within the scope of the applied validation rules.

## 5. Inter-Account Transfer Analysis

| Year | Transfers | Total Amount | Average Transfer |
|---|---:|---:|---:|
| 2022 | 12 | 53,829 | 4,485.75 |
| 2023 | 12 | 56,788 | 4,732.33 |
| Total | 24 | 110,617 | 4,609.04 |

Key Findings:

- Secondary Checking received 24 incoming transfers
  across the two-year analysis period.
- One incoming transfer was recorded each month.
- Annual incoming transfer volume increased by approximately
  5.50% from 2022 to 2023.
- The recurring funding pattern suggests a structured
  account funding process.
- All 24 incoming transfers remained unmatched against
  Main Checking debit transactions.

Transfer Matching Results:

| Matching Method | Matched | Unmatched | Coverage |
|---|---:|---:|---:|
| Exact Date and Amount | 0 | 24 | 0% |
| Amount and +/- 3 Days | 0 | 24 | 0% |

The unmatched transfer amount totaled 110,617.

Potential explanations include external funding accounts,
aggregated transfers, split transactions, or incomplete
transaction coverage.

These explanations require additional evidence and should
not be treated as confirmed causes.

## 6. Credit Card Payment Reconciliation

| Year | Payments | Payment Amount | Matched | Unmatched |
|---|---:|---:|---:|---:|
| 2022 | 15 | 7,443 | 0 | 15 |
| 2023 | 13 | 7,703 | 0 | 13 |
| Total | 28 | 15,146 | 0 | 28 |

Key Findings:

- A total of 28 credit card payments were analyzed.
- No corresponding checking account debit candidates were
  identified using exact amounts and a three-day tolerance.
- The unmatched payment amount totaled 15,146.
- Cross-account payment candidate coverage was 0%.
- Annual payment amounts increased despite a reduction
  in payment transaction frequency.

The results indicate a payment traceability limitation
rather than a confirmed financial loss or accounting error.

## 7. Monthly Credit Card Balance Reconciliation

- All 24 monthly credit card balances reconciled successfully.
- Monthly expected closing balances matched recorded balances.
- No monthly balance discrepancies were identified.
- Credit card outstanding balances increased throughout
  the analysis period.

| Period | Closing Balance |
|---|---:|
| January 2022 | 1,152 |
| December 2022 | 10,240 |
| December 2023 | 21,651 |

Additional Findings:

- Total credit card purchases amounted to 36,797.
- Total credit card payments amounted to 15,146.
- Payments covered approximately 41.16% of total purchases.
- Outstanding credit card liability increased by 11,411
  during 2023.
- The December 2023 closing balance was approximately
  111.44% higher than the December 2022 closing balance.

The increasing outstanding balance represents a potential
liquidity and liability management concern.

## 8. Financial Reconciliation Scorecard

| Control | Result | Status |
|---|---|---|
| Account Closing Balance Validation | 3/3 | Passed |
| Running Balance Validation | 1,055/1,055 | Passed |
| Balance Discrepancies | 0 | Passed |
| Cross-Account Transaction ID Overlaps | 0 | Passed |
| Potential Duplicate Groups | 0 | Passed |
| Monthly Credit Card Reconciliation | 24/24 | Passed |
| Inter-Account Transfer Matching | 0/24 | Review Required |
| Credit Card Payment Matching | 0/28 | Review Required |

The financial accounts demonstrate strong internal balance
consistency. However, cross-account reconciliation remains
incomplete due to missing matching evidence.

## 9. Business Recommendations

- Introduce standardized transfer reference identifiers
  across financial accounts.
- Obtain additional bank statements and funding account
  transaction records.
- Establish automated one-to-one and one-to-many
  transaction matching controls.
- Maintain a reconciliation exception tracker for unmatched
  transfers and credit card payments.
- Implement monthly credit card liability monitoring.
- Investigate the funding sources associated with recurring
  Secondary Checking transfers.
- Separate internal balance validation from external
  transaction reconciliation in financial reporting.
- Obtain independently verified opening and closing
  statement balances.

## 10. Analytical Limitations

- Opening balances were inferred rather than independently
  verified.
- Transaction timestamps and settlement reference IDs
  were unavailable.
- Cross-account matching used exact transaction amounts
  and a +/- 3 calendar day tolerance.
- Split payments and aggregated transfers were not
  evaluated by the current matching methodology.
- Duplicate detection was limited to the selected
  transaction attributes.
- External bank statements and general ledger records
  were unavailable for independent reconciliation.
- Currency information was not independently established.
- Unmatched transactions should not be classified as
  confirmed accounting errors or financial losses.

## Day 3 Conclusion

Day 3 successfully validated the internal financial consistency
of all three accounts.

All 1,055 eligible running balance checks and 24 monthly
credit card balance checks passed without discrepancies.

However, 24 inter-account transfers totaling 110,617 and
28 credit card payments totaling 15,146 remained unmatched.

The analysis highlights the distinction between internal
balance accuracy and complete cross-account reconciliation.

The findings establish a foundation for payroll reconciliation,
financial exception management, and automated financial controls.

---

# Day 4 – Payroll Analytics & Reconciliation

## 1. Objective

Analyze payroll expenditure, employee compensation, tax deductions,
employer contributions, gross-to-net calculations, and payroll-to-bank
reconciliation to identify financial control gaps.

## 2. Payroll Overview

| Metric | Gusto Payroll | Gusto Payroll BC |
|---|---:|---:|
| Total Records | 92 | 266 |
| Unique Payees | 4 | 6 |
| Payroll Dates | 23 | 52 |
| Recorded Payments / Net Pay | 159,854 | 306,005.64 |

A total of 358 payroll records were analyzed across both datasets.
The payroll sources were evaluated independently.

## 3. Annual Payroll Performance

### Gusto Payroll

| Year | Payment Records | Total Payroll |
|---|---:|---:|
| 2022 | 44 | 76,488 |
| 2023 | 48 | 83,366 |
| Total | 92 | 159,854 |

Key Findings:

- Recorded annual payroll increased by 6,878, representing 8.99% growth.
- The number of unique payees remained constant at four.
- The annual increase was influenced by 12 observed payroll months
  in 2023 compared with 11 in 2022.
- Employee payments totaled 132,001, representing 82.58% of payroll.
- Contractor payments totaled 27,853, representing 17.42% of payroll.

### Gusto Payroll BC

| Year | Gross Pay | Net Pay | Records |
|---|---:|---:|---:|
| 2022 | 201,149.99 | 155,570.23 | 136 |
| 2023 | 194,361.63 | 150,435.41 | 130 |
| Total | 395,511.62 | 306,005.64 | 266 |

- Gross payroll decreased by approximately 3.37% in 2023.
- Net payroll decreased by approximately 3.30%.
- Unique payees decreased from six to five.
- Seasonal Barista payments were recorded in 2022 but not in 2023.

## 4. Compensation Analysis

### Gusto Payroll by Role

| Role | Total Compensation | Payroll Share |
|---|---:|---:|
| Barista | 81,246 | 50.83% |
| Manager | 50,755 | 31.75% |
| Marketing Contractor | 27,853 | 17.42% |

### BC Payroll by Role

| Role | Gross Compensation |
|---|---:|
| Barista | 133,720.57 |
| Owner | 103,913.91 |
| Manager | 77,792.97 |
| Independent Contractor | 72,880.42 |
| Seasonal Barista | 7,203.75 |

Baristas represented the largest combined compensation category
in both payroll datasets. The Owner received the highest individual
gross compensation in the BC payroll dataset.

## 5. Payroll Taxes and Employer Contributions

| Deduction Category | Total Amount |
|---|---:|
| Federal Tax | 46,003.87 |
| Provincial Tax | 19,046.79 |
| Employee CPP | 19,196.57 |
| Employee EI | 5,258.92 |
| Other Deductions | 0.00 |
| Total Recorded Deductions | 89,506.15 |

Key Findings:

- Federal tax represented 51.40% of recorded deductions.
- Non-contractor roles had an effective deduction rate of 24.58%.
- Independent contractors had an effective deduction rate of 14%.
- Total employer CPP contributions were 19,196.57.
- Total employer EI contributions were 7,362.43.
- Total employer contributions amounted to 26,559.00.
- Estimated base employer payroll cost was 422,070.62.
- Non-contractor roles had an employer contribution rate of 8.23%.

## 6. Gross-to-Net Payroll Reconciliation

| Reconciliation Status | Records | Percentage |
|---|---:|---:|
| Base Formula Match | 256 | 96.24% |
| Unreconciled | 10 | 3.76% |
| Total | 266 | 100% |

Reconciliation Formula:

Expected Net Pay = Gross Pay - Recorded Deductions

Key Findings:

- 256 payroll records matched the base formula within the
  configured tolerance of 0.01.
- Ten records remained outside the configured tolerance.
- The total minimum absolute difference for these exceptions
  was only 0.14.
- The maximum exception difference was 0.02.
- Minor differences suggest potential rounding-related variances,
  rather than material payroll calculation errors.

## 7. Payroll-to-Bank Reconciliation

| Metric | Result |
|---|---:|
| Recorded Gusto Payroll | 159,854 |
| Secondary Checking Payroll Debits | 97,811 |
| Aggregate Amount Difference | 62,043 |
| Bank-to-Payroll Amount Ratio | 61.19% |
| Months Evaluated | 24 |
| Matching Months | 0 |
| Months Requiring Review | 24 |

Key Findings:

- No monthly payroll amount matched the corresponding bank amount.
- January 2022 had no corresponding Gusto payroll records.
- The remaining 23 months had payroll amount differences.
- Bank payroll debits represented 61.19% of recorded Gusto payments.
- Missing settlement references prevent definitive transaction-level
  reconciliation.
- The aggregate difference is an investigation item, not a
  confirmed financial loss or unpaid payroll balance.

## 8. Payroll Financial Control Scorecard

| Financial Control | Pass Rate | Status |
|---|---:|---|
| Gusto Positive Payments | 100% | Passed |
| Gusto Employee-Date Uniqueness | 100% | Passed |
| BC Employee-Date Uniqueness | 100% | Passed |
| BC Positive Gross Pay | 100% | Passed |
| BC Nonnegative Net Pay | 100% | Passed |
| BC Nonnegative Deductions | 100% | Passed |
| BC Nonnegative Employer Contributions | 100% | Passed |
| BC Gross-to-Net Reconciliation | 96.24% | Review Required |
| Gusto Monthly Bank Matching | 0% | Review Required |

Seven of nine payroll controls passed completely.
The remaining two controls require additional investigation.

## 9. Business Recommendations

- Implement automated payroll-to-bank reconciliation.
- Introduce common payroll batch and settlement identifiers.
- Use fixed-precision decimal calculations for financial amounts.
- Establish an approved payroll rounding tolerance.
- Monitor monthly payroll reconciliation exceptions.
- Include employer contributions in workforce cost forecasting.
- Investigate missing payroll periods and funding account differences.

## 10. Dataset Limitations

- Payroll currency and organizational relationships are unverified.
- Payroll datasets cannot be safely consolidated without additional
  supporting information.
- Bank and payroll records lack common settlement identifiers.
- Gross-to-net differences may be affected by rounding and
  floating-point precision.
- Estimated employer costs exclude unverified benefits and expenses.
- Payroll deduction rates describe the dataset and do not establish
  statutory tax compliance.

## 11. Conclusion

Day 4 established a comprehensive payroll analytics and reconciliation
framework covering compensation, deductions, employer costs, and
financial controls.

The BC payroll dataset achieved a 96.24% gross-to-net reconciliation
rate, with only minor monetary exceptions. However, payroll-to-bank
matching identified an aggregate amount difference of 62,043 that
requires further investigation.

These findings demonstrate the importance of automated reconciliation,
financial data precision, and exception-based monitoring.

Status: Completed
