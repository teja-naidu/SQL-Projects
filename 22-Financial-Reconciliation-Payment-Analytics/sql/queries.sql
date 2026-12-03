
-- ============================================================
-- PROJECT 22: FINANCIAL RECONCILIATION & PAYMENT ANALYTICS
-- DATABASE: DuckDB
-- DAY 1: DATA EXPLORATION & FINANCIAL DATA QUALITY
-- ============================================================


-- ============================================================
-- QUERY 1: Dataset Record Counts
-- ============================================================

SELECT 'Main Checking Account' AS dataset,
       COUNT(*) AS total_records
FROM checking_account_main

UNION ALL

SELECT 'Secondary Checking Account', COUNT(*)
FROM checking_account_secondary

UNION ALL

SELECT 'Credit Card Account', COUNT(*)
FROM credit_card_account

UNION ALL

SELECT 'Gusto Payroll', COUNT(*)
FROM gusto_payroll

UNION ALL

SELECT 'Gusto Payroll BC', COUNT(*)
FROM gusto_payroll_bc

UNION ALL

SELECT 'Total Records',
       (SELECT COUNT(*) FROM checking_account_main)
       + (SELECT COUNT(*) FROM checking_account_secondary)
       + (SELECT COUNT(*) FROM credit_card_account)
       + (SELECT COUNT(*) FROM gusto_payroll)
       + (SELECT COUNT(*) FROM gusto_payroll_bc);


-- ============================================================
-- QUERY 2: Dataset Schema Validation
-- ============================================================

SELECT
    table_name,
    ordinal_position,
    column_name,
    data_type,
    is_nullable
FROM information_schema.columns
WHERE table_name IN (
    'checking_account_main',
    'checking_account_secondary',
    'credit_card_account',
    'gusto_payroll',
    'gusto_payroll_bc'
)
ORDER BY table_name, ordinal_position;


-- ============================================================
-- QUERY 3: Transaction and Payroll Date Coverage
-- ============================================================

SELECT
    'Main Checking Account' AS dataset,
    MIN(CAST(date AS DATE)) AS earliest_date,
    MAX(CAST(date AS DATE)) AS latest_date,
    COUNT(DISTINCT date) AS distinct_dates,
    DATE_DIFF('day', MIN(CAST(date AS DATE)),
                     MAX(CAST(date AS DATE))) + 1 AS coverage_days
FROM checking_account_main

UNION ALL

SELECT
    'Secondary Checking Account',
    MIN(CAST(date AS DATE)),
    MAX(CAST(date AS DATE)),
    COUNT(DISTINCT date),
    DATE_DIFF('day', MIN(CAST(date AS DATE)),
                     MAX(CAST(date AS DATE))) + 1
FROM checking_account_secondary

UNION ALL

SELECT
    'Credit Card Account',
    MIN(CAST(date AS DATE)),
    MAX(CAST(date AS DATE)),
    COUNT(DISTINCT date),
    DATE_DIFF('day', MIN(CAST(date AS DATE)),
                     MAX(CAST(date AS DATE))) + 1
FROM credit_card_account

UNION ALL

SELECT
    'Gusto Payroll',
    MIN(CAST(pay_date AS DATE)),
    MAX(CAST(pay_date AS DATE)),
    COUNT(DISTINCT pay_date),
    DATE_DIFF('day', MIN(CAST(pay_date AS DATE)),
                     MAX(CAST(pay_date AS DATE))) + 1
FROM gusto_payroll

UNION ALL

SELECT
    'Gusto Payroll BC',
    MIN(CAST(Pay_Date AS DATE)),
    MAX(CAST(Pay_Date AS DATE)),
    COUNT(DISTINCT Pay_Date),
    DATE_DIFF('day', MIN(CAST(Pay_Date AS DATE)),
                     MAX(CAST(Pay_Date AS DATE))) + 1
FROM gusto_payroll_bc;


-- ============================================================
-- QUERY 4: Bank and Credit Card Missing Value Validation
-- ============================================================

WITH account_data AS (
    SELECT
        'Main Checking' AS account_name,
        date,
        transaction_id,
        description AS transaction_description,
        category,
        type,
        amount,
        balance
    FROM checking_account_main

    UNION ALL

    SELECT
        'Secondary Checking',
        date,
        transaction_id,
        description,
        category,
        type,
        amount,
        balance
    FROM checking_account_secondary

    UNION ALL

    SELECT
        'Credit Card',
        date,
        transaction_id,
        vendor,
        category,
        type,
        amount,
        balance
    FROM credit_card_account
)
SELECT
    account_name,
    COUNT(*) AS total_records,
    COUNT(*) - COUNT(date) AS missing_dates,
    COUNT(*) - COUNT(transaction_id) AS missing_transaction_ids,
    COUNT(*) - COUNT(transaction_description) AS missing_descriptions,
    COUNT(*) - COUNT(category) AS missing_categories,
    COUNT(*) - COUNT(type) AS missing_transaction_types,
    COUNT(*) - COUNT(amount) AS missing_amounts,
    COUNT(*) - COUNT(balance) AS missing_balances
FROM account_data
GROUP BY account_name
ORDER BY account_name;


-- ============================================================
-- QUERY 5: Payroll Missing Value Validation
-- ============================================================

SELECT
    'Gusto Payroll' AS dataset,
    COUNT(*) AS total_records,
    COUNT(*) - COUNT(pay_date) AS missing_pay_dates,
    COUNT(*) - COUNT(employee_id) AS missing_employee_ids,
    COUNT(*) - COUNT(employee_name) AS missing_employee_names,
    COUNT(*) - COUNT(role) AS missing_roles,
    COUNT(*) - COUNT(type) AS missing_payment_types,
    COUNT(*) - COUNT(amount) AS missing_amounts,
    COUNT(*) - COUNT(account) AS missing_accounts
FROM gusto_payroll;

SELECT
    'Gusto Payroll BC' AS dataset,
    COUNT(*) AS total_records,
    COUNT(*) - COUNT(Employee_ID) AS missing_employee_ids,
    COUNT(*) - COUNT(Employee_Name) AS missing_employee_names,
    COUNT(*) - COUNT(Role) AS missing_roles,
    COUNT(*) - COUNT(Pay_Date) AS missing_pay_dates,
    COUNT(*) - COUNT(Gross_Pay) AS missing_gross_pay,
    COUNT(*) - COUNT(Federal_Tax) AS missing_federal_tax,
    COUNT(*) - COUNT(Provincial_Tax) AS missing_provincial_tax,
    COUNT(*) - COUNT(CPP) AS missing_cpp,
    COUNT(*) - COUNT(EI) AS missing_ei,
    COUNT(*) - COUNT(Other_Deductions) AS missing_other_deductions,
    COUNT(*) - COUNT(Net_Pay) AS missing_net_pay,
    COUNT(*) - COUNT(Employer_CPP) AS missing_employer_cpp,
    COUNT(*) - COUNT(Employer_EI) AS missing_employer_ei,
    COUNT(*) - COUNT(Tips) AS missing_tips,
    COUNT(*) - COUNT(Travel_Reimbursement) AS missing_reimbursements
FROM gusto_payroll_bc;


-- ============================================================
-- QUERY 6: Fully Duplicated Record Detection
-- ============================================================

SELECT
    'Main Checking' AS dataset,
    COUNT(*) AS total_records,
    COUNT(*) - (
        SELECT COUNT(*)
        FROM (SELECT DISTINCT * FROM checking_account_main)
    ) AS duplicate_records
FROM checking_account_main

UNION ALL

SELECT
    'Secondary Checking',
    COUNT(*),
    COUNT(*) - (
        SELECT COUNT(*)
        FROM (SELECT DISTINCT * FROM checking_account_secondary)
    )
FROM checking_account_secondary

UNION ALL

SELECT
    'Credit Card',
    COUNT(*),
    COUNT(*) - (
        SELECT COUNT(*)
        FROM (SELECT DISTINCT * FROM credit_card_account)
    )
FROM credit_card_account

UNION ALL

SELECT
    'Gusto Payroll',
    COUNT(*),
    COUNT(*) - (
        SELECT COUNT(*)
        FROM (SELECT DISTINCT * FROM gusto_payroll)
    )
FROM gusto_payroll

UNION ALL

SELECT
    'Gusto Payroll BC',
    COUNT(*),
    COUNT(*) - (
        SELECT COUNT(*)
        FROM (SELECT DISTINCT * FROM gusto_payroll_bc)
    )
FROM gusto_payroll_bc;


-- ============================================================
-- QUERY 7: Transaction Identifier Uniqueness
-- ============================================================

WITH transactions AS (
    SELECT 'Main Checking' AS account_name, transaction_id
    FROM checking_account_main

    UNION ALL

    SELECT 'Secondary Checking', transaction_id
    FROM checking_account_secondary

    UNION ALL

    SELECT 'Credit Card', transaction_id
    FROM credit_card_account
)
SELECT
    account_name,
    COUNT(*) AS total_records,
    COUNT(transaction_id) AS non_null_ids,
    COUNT(DISTINCT transaction_id) AS unique_transaction_ids,
    COUNT(transaction_id) - COUNT(DISTINCT transaction_id)
        AS repeated_transaction_ids
FROM transactions
GROUP BY account_name
ORDER BY account_name;


-- ============================================================
-- QUERY 8: Transaction Type Distribution
-- ============================================================

WITH transactions AS (
    SELECT
        'Main Checking' AS account_name,
        type,
        amount
    FROM checking_account_main

    UNION ALL

    SELECT
        'Secondary Checking',
        type,
        amount
    FROM checking_account_secondary

    UNION ALL

    SELECT
        'Credit Card',
        type,
        amount
    FROM credit_card_account
)
SELECT
    account_name,
    type AS transaction_type,
    COUNT(*) AS transaction_count,
    ROUND(SUM(amount), 2) AS total_amount,
    ROUND(AVG(amount), 2) AS average_amount,
    ROUND(
        100.0 * COUNT(*) /
        SUM(COUNT(*)) OVER (PARTITION BY account_name),
        2
    ) AS transaction_percentage
FROM transactions
GROUP BY account_name, type
ORDER BY account_name, transaction_count DESC;


-- ============================================================
-- QUERY 9: Transaction Category Distribution
-- ============================================================

WITH transactions AS (
    SELECT
        'Main Checking' AS account_name,
        category,
        amount
    FROM checking_account_main

    UNION ALL

    SELECT
        'Secondary Checking',
        category,
        amount
    FROM checking_account_secondary

    UNION ALL

    SELECT
        'Credit Card',
        category,
        amount
    FROM credit_card_account
)
SELECT
    account_name,
    category,
    COUNT(*) AS transaction_count,
    ROUND(SUM(amount), 2) AS total_amount,
    ROUND(AVG(amount), 2) AS average_amount,
    ROUND(
        100.0 * COUNT(*) /
        SUM(COUNT(*)) OVER (PARTITION BY account_name),
        2
    ) AS transaction_percentage
FROM transactions
GROUP BY account_name, category
ORDER BY account_name, transaction_count DESC;


-- ============================================================
-- QUERY 10: Transaction Amount and Balance Validation
-- ============================================================

WITH transactions AS (
    SELECT
        'Main Checking' AS account_name,
        amount,
        balance
    FROM checking_account_main

    UNION ALL

    SELECT
        'Secondary Checking',
        amount,
        balance
    FROM checking_account_secondary

    UNION ALL

    SELECT
        'Credit Card',
        amount,
        balance
    FROM credit_card_account
)
SELECT
    account_name,
    COUNT(*) AS total_transactions,
    MIN(amount) AS minimum_transaction_amount,
    MAX(amount) AS maximum_transaction_amount,
    ROUND(AVG(amount), 2) AS average_transaction_amount,
    ROUND(MEDIAN(amount), 2) AS median_transaction_amount,
    COUNT(*) FILTER (WHERE amount = 0) AS zero_amount_transactions,
    COUNT(*) FILTER (WHERE amount < 0) AS negative_amount_transactions,
    MIN(balance) AS minimum_balance,
    MAX(balance) AS maximum_balance,
    COUNT(*) FILTER (WHERE balance < 0) AS negative_balance_records
FROM transactions
GROUP BY account_name
ORDER BY account_name;


-- ============================================================
-- QUERY 11: Monthly Transaction Coverage
-- ============================================================

WITH transactions AS (
    SELECT
        'Main Checking' AS account_name,
        CAST(date AS DATE) AS transaction_date
    FROM checking_account_main

    UNION ALL

    SELECT
        'Secondary Checking',
        CAST(date AS DATE)
    FROM checking_account_secondary

    UNION ALL

    SELECT
        'Credit Card',
        CAST(date AS DATE)
    FROM credit_card_account
)
SELECT
    YEAR(transaction_date) AS transaction_year,
    MONTH(transaction_date) AS transaction_month,
    COUNT(*) FILTER (
        WHERE account_name = 'Main Checking'
    ) AS main_checking_transactions,
    COUNT(*) FILTER (
        WHERE account_name = 'Secondary Checking'
    ) AS secondary_checking_transactions,
    COUNT(*) FILTER (
        WHERE account_name = 'Credit Card'
    ) AS credit_card_transactions,
    COUNT(*) AS total_transactions
FROM transactions
GROUP BY
    YEAR(transaction_date),
    MONTH(transaction_date)
ORDER BY transaction_year, transaction_month;


-- ============================================================
-- QUERY 12: Payroll Employee Identifier Validation
-- ============================================================

SELECT
    'Gusto Payroll' AS dataset,
    COUNT(*) AS payroll_records,
    COUNT(DISTINCT employee_id) AS unique_employee_ids,
    COUNT(DISTINCT employee_name) AS unique_employee_names,
    COUNT(DISTINCT role) AS unique_roles,
    COUNT(DISTINCT pay_date) AS unique_pay_dates,
    COUNT(DISTINCT (employee_id, pay_date))
        AS unique_employee_pay_date_combinations,
    COUNT(*) - COUNT(DISTINCT (employee_id, pay_date))
        AS repeated_employee_pay_date_combinations
FROM gusto_payroll

UNION ALL

SELECT
    'Gusto Payroll BC',
    COUNT(*),
    COUNT(DISTINCT Employee_ID),
    COUNT(DISTINCT Employee_Name),
    COUNT(DISTINCT Role),
    COUNT(DISTINCT Pay_Date),
    COUNT(DISTINCT (Employee_ID, Pay_Date)),
    COUNT(*) - COUNT(DISTINCT (Employee_ID, Pay_Date))
FROM gusto_payroll_bc;


-- ============================================================
-- QUERY 13: Payroll Role and Payment Type Distribution
-- ============================================================

SELECT
    role,
    type AS payment_type,
    COUNT(DISTINCT employee_id) AS unique_employees,
    COUNT(*) AS payroll_records,
    ROUND(SUM(amount), 2) AS total_payroll_amount,
    ROUND(AVG(amount), 2) AS average_payment,
    MIN(amount) AS minimum_payment,
    MAX(amount) AS maximum_payment
FROM gusto_payroll
GROUP BY role, type
ORDER BY total_payroll_amount DESC;

SELECT
    Role AS employee_role,
    COUNT(DISTINCT Employee_ID) AS unique_employees,
    COUNT(*) AS payroll_records,
    ROUND(SUM(Gross_Pay), 2) AS total_gross_pay,
    ROUND(SUM(Net_Pay), 2) AS total_net_pay,
    ROUND(AVG(Gross_Pay), 2) AS average_gross_pay,
    ROUND(AVG(Net_Pay), 2) AS average_net_pay
FROM gusto_payroll_bc
GROUP BY Role
ORDER BY total_gross_pay DESC;


-- ============================================================
-- QUERY 14: Payroll Financial Amount Validation
-- ============================================================

SELECT
    'Gusto Payroll' AS dataset,
    COUNT(*) AS payroll_records,
    MIN(amount) AS minimum_payment,
    MAX(amount) AS maximum_payment,
    ROUND(AVG(amount), 2) AS average_payment,
    COUNT(*) FILTER (WHERE amount = 0) AS zero_payments,
    COUNT(*) FILTER (WHERE amount < 0) AS negative_payments
FROM gusto_payroll;

SELECT
    COUNT(*) AS payroll_records,
    COUNT(*) FILTER (WHERE Gross_Pay <= 0)
        AS non_positive_gross_pay,
    COUNT(*) FILTER (WHERE Net_Pay < 0)
        AS negative_net_pay,
    COUNT(*) FILTER (WHERE Federal_Tax < 0)
        AS negative_federal_tax,
    COUNT(*) FILTER (WHERE Provincial_Tax < 0)
        AS negative_provincial_tax,
    COUNT(*) FILTER (WHERE CPP < 0)
        AS negative_cpp,
    COUNT(*) FILTER (WHERE EI < 0)
        AS negative_ei,
    COUNT(*) FILTER (WHERE Other_Deductions < 0)
        AS negative_other_deductions,
    COUNT(*) FILTER (WHERE Employer_CPP < 0)
        AS negative_employer_cpp,
    COUNT(*) FILTER (WHERE Employer_EI < 0)
        AS negative_employer_ei,
    COUNT(*) FILTER (WHERE Tips < 0)
        AS negative_tips,
    COUNT(*) FILTER (WHERE Travel_Reimbursement < 0)
        AS negative_reimbursements,
    COUNT(*) FILTER (WHERE Net_Pay > Gross_Pay)
        AS net_pay_exceeds_gross_pay
FROM gusto_payroll_bc;


-- ============================================================
-- QUERY 15: Consolidated Data Quality Scorecard
-- ============================================================

WITH quality_metrics AS (
    SELECT
        'Main Checking' AS dataset,
        COUNT(*) AS total_records,
        COUNT(*) FILTER (
            WHERE date IS NULL
               OR transaction_id IS NULL
               OR description IS NULL
               OR category IS NULL
               OR type IS NULL
               OR amount IS NULL
               OR balance IS NULL
        ) AS incomplete_records,
        COUNT(*) FILTER (
            WHERE TRY_CAST(date AS DATE) IS NULL
        ) AS invalid_date_records,
        COUNT(*) FILTER (
            WHERE amount <= 0
        ) AS amount_review_records,
        COUNT(*) FILTER (
            WHERE date IS NOT NULL
              AND transaction_id IS NOT NULL
              AND description IS NOT NULL
              AND category IS NOT NULL
              AND type IS NOT NULL
              AND amount IS NOT NULL
              AND balance IS NOT NULL
              AND TRY_CAST(date AS DATE) IS NOT NULL
              AND amount > 0
        ) AS passing_records
    FROM checking_account_main

    UNION ALL

    SELECT
        'Secondary Checking',
        COUNT(*),
        COUNT(*) FILTER (
            WHERE date IS NULL
               OR transaction_id IS NULL
               OR description IS NULL
               OR category IS NULL
               OR type IS NULL
               OR amount IS NULL
               OR balance IS NULL
        ),
        COUNT(*) FILTER (
            WHERE TRY_CAST(date AS DATE) IS NULL
        ),
        COUNT(*) FILTER (WHERE amount <= 0),
        COUNT(*) FILTER (
            WHERE date IS NOT NULL
              AND transaction_id IS NOT NULL
              AND description IS NOT NULL
              AND category IS NOT NULL
              AND type IS NOT NULL
              AND amount IS NOT NULL
              AND balance IS NOT NULL
              AND TRY_CAST(date AS DATE) IS NOT NULL
              AND amount > 0
        )
    FROM checking_account_secondary

    UNION ALL

    SELECT
        'Credit Card',
        COUNT(*),
        COUNT(*) FILTER (
            WHERE date IS NULL
               OR transaction_id IS NULL
               OR vendor IS NULL
               OR category IS NULL
               OR type IS NULL
               OR amount IS NULL
               OR balance IS NULL
        ),
        COUNT(*) FILTER (
            WHERE TRY_CAST(date AS DATE) IS NULL
        ),
        COUNT(*) FILTER (WHERE amount <= 0),
        COUNT(*) FILTER (
            WHERE date IS NOT NULL
              AND transaction_id IS NOT NULL
              AND vendor IS NOT NULL
              AND category IS NOT NULL
              AND type IS NOT NULL
              AND amount IS NOT NULL
              AND balance IS NOT NULL
              AND TRY_CAST(date AS DATE) IS NOT NULL
              AND amount > 0
        )
    FROM credit_card_account

    UNION ALL

    SELECT
        'Gusto Payroll',
        COUNT(*),
        COUNT(*) FILTER (
            WHERE pay_date IS NULL
               OR employee_id IS NULL
               OR employee_name IS NULL
               OR role IS NULL
               OR type IS NULL
               OR amount IS NULL
               OR account IS NULL
        ),
        COUNT(*) FILTER (
            WHERE TRY_CAST(pay_date AS DATE) IS NULL
        ),
        COUNT(*) FILTER (WHERE amount <= 0),
        COUNT(*) FILTER (
            WHERE pay_date IS NOT NULL
              AND employee_id IS NOT NULL
              AND employee_name IS NOT NULL
              AND role IS NOT NULL
              AND type IS NOT NULL
              AND amount IS NOT NULL
              AND account IS NOT NULL
              AND TRY_CAST(pay_date AS DATE) IS NOT NULL
              AND amount > 0
        )
    FROM gusto_payroll

    UNION ALL

    SELECT
        'Gusto Payroll BC',
        COUNT(*),
        COUNT(*) FILTER (
            WHERE Employee_ID IS NULL
               OR Employee_Name IS NULL
               OR Role IS NULL
               OR Pay_Date IS NULL
               OR Gross_Pay IS NULL
               OR Net_Pay IS NULL
               OR Federal_Tax IS NULL
               OR Provincial_Tax IS NULL
               OR CPP IS NULL
               OR EI IS NULL
               OR Other_Deductions IS NULL
               OR Employer_CPP IS NULL
               OR Employer_EI IS NULL
               OR Tips IS NULL
               OR Travel_Reimbursement IS NULL
        ),
        COUNT(*) FILTER (
            WHERE TRY_CAST(Pay_Date AS DATE) IS NULL
        ),
        COUNT(*) FILTER (
            WHERE Gross_Pay <= 0 OR Net_Pay < 0
        ),
        COUNT(*) FILTER (
            WHERE Employee_ID IS NOT NULL
              AND Employee_Name IS NOT NULL
              AND Role IS NOT NULL
              AND Pay_Date IS NOT NULL
              AND Gross_Pay IS NOT NULL
              AND Net_Pay IS NOT NULL
              AND Federal_Tax IS NOT NULL
              AND Provincial_Tax IS NOT NULL
              AND CPP IS NOT NULL
              AND EI IS NOT NULL
              AND Other_Deductions IS NOT NULL
              AND Employer_CPP IS NOT NULL
              AND Employer_EI IS NOT NULL
              AND Tips IS NOT NULL
              AND Travel_Reimbursement IS NOT NULL
              AND TRY_CAST(Pay_Date AS DATE) IS NOT NULL
              AND Gross_Pay > 0
              AND Net_Pay >= 0
        )
    FROM gusto_payroll_bc
)
SELECT
    dataset,
    total_records,
    incomplete_records,
    invalid_date_records,
    amount_review_records,
    passing_records,
    total_records - passing_records AS records_requiring_review,
    ROUND(
        100.0 * passing_records / NULLIF(total_records, 0),
        2
    ) AS basic_quality_score_percentage,
    CASE
        WHEN passing_records = total_records
            THEN 'Passed Basic Checks'
        ELSE 'Requires Review'
    END AS data_quality_status
FROM quality_metrics
ORDER BY dataset;


-- ============================================================
-- END OF DAY 1
-- ============================================================


-- ============================================================
-- DAY 2: FINANCIAL PERFORMANCE & CASH FLOW ANALYTICS
-- ============================================================


-- ============================================================
-- QUERY 16: Annual Sales Revenue
-- ============================================================

SELECT
    YEAR(date) AS revenue_year,
    COUNT(*) AS revenue_transactions,
    SUM(amount) AS total_sales_revenue,
    ROUND(AVG(amount), 2) AS average_sales_transaction,
    MIN(amount) AS minimum_sales_transaction,
    MAX(amount) AS maximum_sales_transaction
FROM checking_account_main
WHERE category = 'Sales Revenue'
  AND type = 'Credit'
GROUP BY YEAR(date)
ORDER BY revenue_year;


-- ============================================================
-- QUERY 17: Monthly Sales Revenue
-- ============================================================

SELECT
    YEAR(date) AS revenue_year,
    MONTH(date) AS revenue_month,
    STRFTIME(date, '%Y-%m') AS month_period,
    COUNT(*) AS revenue_transactions,
    SUM(amount) AS monthly_sales_revenue,
    ROUND(AVG(amount), 2) AS average_sales_transaction
FROM checking_account_main
WHERE category = 'Sales Revenue'
  AND type = 'Credit'
GROUP BY
    YEAR(date),
    MONTH(date),
    STRFTIME(date, '%Y-%m')
ORDER BY revenue_year, revenue_month;


-- ============================================================
-- QUERY 18: Month-over-Month Revenue Growth
-- ============================================================

WITH monthly_revenue AS (
    SELECT
        DATE_TRUNC('month', date)::DATE AS revenue_month,
        SUM(amount) AS total_revenue
    FROM checking_account_main
    WHERE category = 'Sales Revenue'
      AND type = 'Credit'
    GROUP BY DATE_TRUNC('month', date)
),
revenue_comparison AS (
    SELECT
        revenue_month,
        total_revenue,
        LAG(total_revenue) OVER (
            ORDER BY revenue_month
        ) AS previous_month_revenue
    FROM monthly_revenue
)
SELECT
    revenue_month,
    total_revenue,
    previous_month_revenue,
    total_revenue - previous_month_revenue
        AS revenue_change,
    ROUND(
        100.0 * (total_revenue - previous_month_revenue)
        / NULLIF(previous_month_revenue, 0),
        2
    ) AS mom_growth_percentage,
    CASE
        WHEN previous_month_revenue IS NULL
            THEN 'Baseline Month'
        WHEN total_revenue > previous_month_revenue
            THEN 'Growth'
        WHEN total_revenue < previous_month_revenue
            THEN 'Decline'
        ELSE 'No Change'
    END AS growth_status
FROM revenue_comparison
ORDER BY revenue_month;


-- ============================================================
-- QUERY 19: Year-over-Year Revenue Growth
-- ============================================================

WITH annual_revenue AS (
    SELECT
        YEAR(date) AS revenue_year,
        SUM(amount) AS total_revenue
    FROM checking_account_main
    WHERE category = 'Sales Revenue'
      AND type = 'Credit'
    GROUP BY YEAR(date)
),
revenue_comparison AS (
    SELECT
        revenue_year,
        total_revenue,
        LAG(total_revenue) OVER (
            ORDER BY revenue_year
        ) AS previous_year_revenue
    FROM annual_revenue
)
SELECT
    revenue_year,
    total_revenue,
    previous_year_revenue,
    total_revenue - previous_year_revenue
        AS annual_revenue_change,
    ROUND(
        100.0 * (total_revenue - previous_year_revenue)
        / NULLIF(previous_year_revenue, 0),
        2
    ) AS yoy_growth_percentage
FROM revenue_comparison
ORDER BY revenue_year;


-- ============================================================
-- QUERY 20: Daily Revenue Performance by Year
-- ============================================================

WITH daily_revenue AS (
    SELECT
        date AS revenue_date,
        SUM(amount) AS daily_sales_revenue
    FROM checking_account_main
    WHERE category = 'Sales Revenue'
      AND type = 'Credit'
    GROUP BY date
)
SELECT
    YEAR(revenue_date) AS revenue_year,
    COUNT(*) AS revenue_generating_days,
    SUM(daily_sales_revenue) AS total_revenue,
    ROUND(AVG(daily_sales_revenue), 2)
        AS average_daily_revenue,
    ROUND(MEDIAN(daily_sales_revenue), 2)
        AS median_daily_revenue,
    MIN(daily_sales_revenue) AS lowest_daily_revenue,
    MAX(daily_sales_revenue) AS highest_daily_revenue,
    ROUND(STDDEV_POP(daily_sales_revenue), 2)
        AS daily_revenue_volatility
FROM daily_revenue
GROUP BY YEAR(revenue_date)
ORDER BY revenue_year;


-- ============================================================
-- QUERY 21: Top 10 Revenue-Generating Days
-- ============================================================

WITH daily_revenue AS (
    SELECT
        date AS revenue_date,
        COUNT(*) AS sales_transactions,
        SUM(amount) AS daily_sales_revenue
    FROM checking_account_main
    WHERE category = 'Sales Revenue'
      AND type = 'Credit'
    GROUP BY date
)
SELECT
    ROW_NUMBER() OVER (
        ORDER BY daily_sales_revenue DESC, revenue_date
    ) AS revenue_rank,
    revenue_date,
    STRFTIME(revenue_date, '%A') AS day_of_week,
    sales_transactions,
    daily_sales_revenue
FROM daily_revenue
ORDER BY daily_sales_revenue DESC, revenue_date
LIMIT 10;


-- ============================================================
-- QUERY 22: Monthly Operating Expenses and COGS
-- ============================================================

SELECT
    DATE_TRUNC('month', date)::DATE AS expense_month,

    COUNT(*) FILTER (
        WHERE category = 'Operating Expense'
    ) AS operating_expense_transactions,

    COALESCE(SUM(amount) FILTER (
        WHERE category = 'Operating Expense'
    ), 0) AS total_operating_expenses,

    COUNT(*) FILTER (
        WHERE category = 'COGS'
    ) AS cogs_transactions,

    COALESCE(SUM(amount) FILTER (
        WHERE category = 'COGS'
    ), 0) AS total_cogs,

    SUM(amount) AS total_recorded_expenses

FROM checking_account_main
WHERE type = 'Debit'
  AND category IN ('Operating Expense', 'COGS')
GROUP BY DATE_TRUNC('month', date)
ORDER BY expense_month;


-- ============================================================
-- QUERY 23: Monthly Gross Profit and Gross Profit Margin
-- Based on Main Checking recorded revenue and COGS
-- ============================================================

WITH monthly_financials AS (
    SELECT
        DATE_TRUNC('month', date)::DATE AS financial_month,

        SUM(CASE
            WHEN category = 'Sales Revenue'
             AND type = 'Credit'
            THEN amount ELSE 0
        END) AS total_revenue,

        SUM(CASE
            WHEN category = 'COGS'
             AND type = 'Debit'
            THEN amount ELSE 0
        END) AS total_cogs

    FROM checking_account_main
    GROUP BY DATE_TRUNC('month', date)
)
SELECT
    financial_month,
    total_revenue,
    total_cogs,
    total_revenue - total_cogs
        AS recorded_gross_profit,
    ROUND(
        100.0 * (total_revenue - total_cogs)
        / NULLIF(total_revenue, 0),
        2
    ) AS recorded_gross_margin_percentage
FROM monthly_financials
ORDER BY financial_month;


-- ============================================================
-- QUERY 24: Annual Recorded Operating Performance
-- Main Checking only; not company-wide net profit
-- ============================================================

WITH annual_financials AS (
    SELECT
        YEAR(date) AS financial_year,

        SUM(CASE
            WHEN category = 'Sales Revenue'
             AND type = 'Credit'
            THEN amount ELSE 0
        END) AS total_revenue,

        SUM(CASE
            WHEN category = 'COGS'
             AND type = 'Debit'
            THEN amount ELSE 0
        END) AS total_cogs,

        SUM(CASE
            WHEN category = 'Operating Expense'
             AND type = 'Debit'
            THEN amount ELSE 0
        END) AS operating_expenses

    FROM checking_account_main
    GROUP BY YEAR(date)
)
SELECT
    financial_year,
    total_revenue,
    total_cogs,
    total_revenue - total_cogs AS recorded_gross_profit,
    operating_expenses,
    total_cogs + operating_expenses
        AS total_recorded_expenses,
    total_revenue - total_cogs - operating_expenses
        AS recorded_operating_surplus,
    ROUND(
        100.0 * (total_revenue - total_cogs)
        / NULLIF(total_revenue, 0),
        2
    ) AS recorded_gross_margin_percentage,
    ROUND(
        100.0 * (
            total_revenue - total_cogs - operating_expenses
        ) / NULLIF(total_revenue, 0),
        2
    ) AS recorded_operating_surplus_percentage
FROM annual_financials
ORDER BY financial_year;


-- ============================================================
-- QUERY 25: Monthly Expense-to-Revenue Ratio
-- ============================================================

WITH monthly_financials AS (
    SELECT
        DATE_TRUNC('month', date)::DATE AS financial_month,

        SUM(CASE
            WHEN category = 'Sales Revenue'
             AND type = 'Credit'
            THEN amount ELSE 0
        END) AS total_revenue,

        SUM(CASE
            WHEN category = 'Operating Expense'
             AND type = 'Debit'
            THEN amount ELSE 0
        END) AS operating_expenses,

        SUM(CASE
            WHEN category = 'COGS'
             AND type = 'Debit'
            THEN amount ELSE 0
        END) AS total_cogs

    FROM checking_account_main
    GROUP BY DATE_TRUNC('month', date)
)
SELECT
    financial_month,
    total_revenue,
    operating_expenses,
    total_cogs,
    operating_expenses + total_cogs
        AS total_recorded_expenses,
    ROUND(
        100.0 * operating_expenses
        / NULLIF(total_revenue, 0),
        2
    ) AS operating_expense_ratio,
    ROUND(
        100.0 * total_cogs
        / NULLIF(total_revenue, 0),
        2
    ) AS cogs_to_revenue_ratio,
    ROUND(
        100.0 * (operating_expenses + total_cogs)
        / NULLIF(total_revenue, 0),
        2
    ) AS total_expense_to_revenue_ratio
FROM monthly_financials
ORDER BY financial_month;


-- ============================================================
-- QUERY 26: Credit Card Spending by Category
-- Excludes credit card payments
-- ============================================================

WITH category_spending AS (
    SELECT
        category,
        COUNT(*) AS purchase_transactions,
        SUM(amount) AS total_spending,
        ROUND(AVG(amount), 2) AS average_purchase_amount,
        MIN(amount) AS minimum_purchase,
        MAX(amount) AS maximum_purchase
    FROM credit_card_account
    WHERE type = 'Debit'
      AND category <> 'Payment'
    GROUP BY category
)
SELECT
    DENSE_RANK() OVER (
        ORDER BY total_spending DESC
    ) AS spending_rank,
    category,
    purchase_transactions,
    total_spending,
    average_purchase_amount,
    minimum_purchase,
    maximum_purchase,
    ROUND(
        100.0 * total_spending
        / NULLIF(SUM(total_spending) OVER (), 0),
        2
    ) AS spending_share_percentage
FROM category_spending
ORDER BY spending_rank;


-- ============================================================
-- QUERY 27: Monthly Credit Card Purchases and Payments
-- ============================================================

WITH monthly_card_activity AS (
    SELECT
        DATE_TRUNC('month', date)::DATE AS financial_month,

        COUNT(*) FILTER (
            WHERE type = 'Debit'
        ) AS purchase_transactions,

        COUNT(*) FILTER (
            WHERE type = 'Credit'
              AND category = 'Payment'
        ) AS payment_transactions,

        SUM(CASE
            WHEN type = 'Debit'
            THEN amount ELSE 0
        END) AS total_purchases,

        SUM(CASE
            WHEN type = 'Credit'
             AND category = 'Payment'
            THEN amount ELSE 0
        END) AS total_payments

    FROM credit_card_account
    GROUP BY DATE_TRUNC('month', date)
)
SELECT
    financial_month,
    purchase_transactions,
    payment_transactions,
    total_purchases,
    total_payments,
    total_purchases - total_payments
        AS purchase_payment_difference,
    ROUND(
        100.0 * total_payments
        / NULLIF(total_purchases, 0),
        2
    ) AS payment_coverage_percentage,

    SUM(total_purchases - total_payments) OVER (
        ORDER BY financial_month
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_net_card_activity,

    CASE
        WHEN total_payments > total_purchases
            THEN 'Payments Exceed Purchases'
        WHEN total_payments = total_purchases
            THEN 'Equal Activity'
        ELSE 'Purchases Exceed Payments'
    END AS monthly_activity_status

FROM monthly_card_activity
ORDER BY financial_month;


-- ============================================================
-- QUERY 28: Main Checking Monthly Cash Flow
-- ============================================================

WITH monthly_cash_flow AS (
    SELECT
        DATE_TRUNC('month', date)::DATE AS financial_month,

        COUNT(*) FILTER (
            WHERE type = 'Credit'
        ) AS inflow_transactions,

        COUNT(*) FILTER (
            WHERE type = 'Debit'
        ) AS outflow_transactions,

        SUM(CASE
            WHEN type = 'Credit'
            THEN amount ELSE 0
        END) AS total_cash_inflows,

        SUM(CASE
            WHEN type = 'Debit'
            THEN amount ELSE 0
        END) AS total_cash_outflows

    FROM checking_account_main
    GROUP BY DATE_TRUNC('month', date)
)
SELECT
    financial_month,
    inflow_transactions,
    outflow_transactions,
    total_cash_inflows,
    total_cash_outflows,
    total_cash_inflows - total_cash_outflows
        AS net_cash_flow,

    SUM(total_cash_inflows - total_cash_outflows) OVER (
        ORDER BY financial_month
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_net_cash_flow,

    ROUND(
        100.0 * total_cash_outflows
        / NULLIF(total_cash_inflows, 0),
        2
    ) AS cash_outflow_percentage,

    CASE
        WHEN total_cash_inflows > total_cash_outflows
            THEN 'Positive Cash Flow'
        WHEN total_cash_inflows = total_cash_outflows
            THEN 'Neutral Cash Flow'
        ELSE 'Negative Cash Flow'
    END AS cash_flow_status

FROM monthly_cash_flow
ORDER BY financial_month;


-- ============================================================
-- QUERY 29: Secondary Checking Funding and Payroll Coverage
-- ============================================================

WITH monthly_funding AS (
    SELECT
        DATE_TRUNC('month', date)::DATE AS financial_month,

        COUNT(*) FILTER (
            WHERE category = 'Transfer'
              AND type = 'Credit'
        ) AS transfer_transactions,

        COUNT(*) FILTER (
            WHERE category = 'Payroll'
              AND type = 'Debit'
        ) AS payroll_transactions,

        SUM(CASE
            WHEN category = 'Transfer'
             AND type = 'Credit'
            THEN amount ELSE 0
        END) AS incoming_transfers,

        SUM(CASE
            WHEN category = 'Payroll'
             AND type = 'Debit'
            THEN amount ELSE 0
        END) AS payroll_outflows

    FROM checking_account_secondary
    GROUP BY DATE_TRUNC('month', date)
)
SELECT
    financial_month,
    transfer_transactions,
    payroll_transactions,
    incoming_transfers,
    payroll_outflows,
    incoming_transfers - payroll_outflows
        AS monthly_funding_surplus,

    ROUND(
        100.0 * incoming_transfers
        / NULLIF(payroll_outflows, 0),
        2
    ) AS payroll_funding_coverage_percentage,

    ROUND(
        100.0 * payroll_outflows
        / NULLIF(incoming_transfers, 0),
        2
    ) AS funding_utilization_percentage,

    SUM(incoming_transfers - payroll_outflows) OVER (
        ORDER BY financial_month
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_funding_surplus,

    CASE
        WHEN incoming_transfers > payroll_outflows
            THEN 'Funding Surplus'
        WHEN incoming_transfers = payroll_outflows
            THEN 'Fully Matched Funding'
        ELSE 'Monthly Funding Shortfall'
    END AS funding_status

FROM monthly_funding
ORDER BY financial_month;


-- ============================================================
-- QUERY 30: Annual Financial Performance Scorecard
-- Source-level metrics; not consolidated financial statements
-- ============================================================

WITH main_checking AS (
    SELECT
        YEAR(date) AS financial_year,

        SUM(CASE
            WHEN category = 'Sales Revenue'
             AND type = 'Credit'
            THEN amount ELSE 0
        END) AS sales_revenue,

        SUM(CASE
            WHEN category = 'COGS'
             AND type = 'Debit'
            THEN amount ELSE 0
        END) AS total_cogs,

        SUM(CASE
            WHEN category = 'Operating Expense'
             AND type = 'Debit'
            THEN amount ELSE 0
        END) AS operating_expenses,

        SUM(CASE
            WHEN type = 'Credit' THEN amount
            WHEN type = 'Debit' THEN -amount
            ELSE 0
        END) AS main_checking_net_cash_flow

    FROM checking_account_main
    GROUP BY YEAR(date)
),
secondary_checking AS (
    SELECT
        YEAR(date) AS financial_year,

        SUM(CASE
            WHEN category = 'Transfer'
             AND type = 'Credit'
            THEN amount ELSE 0
        END) AS incoming_transfers,

        SUM(CASE
            WHEN category = 'Payroll'
             AND type = 'Debit'
            THEN amount ELSE 0
        END) AS payroll_outflows,

        SUM(CASE
            WHEN type = 'Credit' THEN amount
            WHEN type = 'Debit' THEN -amount
            ELSE 0
        END) AS secondary_net_cash_flow

    FROM checking_account_secondary
    GROUP BY YEAR(date)
),
credit_card AS (
    SELECT
        YEAR(date) AS financial_year,

        SUM(CASE
            WHEN type = 'Debit'
            THEN amount ELSE 0
        END) AS card_purchases,

        SUM(CASE
            WHEN type = 'Credit'
             AND category = 'Payment'
            THEN amount ELSE 0
        END) AS card_payments

    FROM credit_card_account
    GROUP BY YEAR(date)
),
payroll AS (
    SELECT
        YEAR(pay_date) AS financial_year,
        COUNT(*) AS payroll_records,
        SUM(amount) AS total_payroll_compensation
    FROM gusto_payroll
    GROUP BY YEAR(pay_date)
),
payroll_bc AS (
    SELECT
        YEAR(Pay_Date) AS financial_year,
        COUNT(*) AS payroll_bc_records,
        SUM(CAST(Gross_Pay AS DECIMAL(18, 2)))
            AS payroll_bc_gross_pay,
        SUM(CAST(Net_Pay AS DECIMAL(18, 2)))
            AS payroll_bc_net_pay
    FROM gusto_payroll_bc
    GROUP BY YEAR(Pay_Date)
),
financial_years AS (
    SELECT financial_year FROM main_checking
    UNION
    SELECT financial_year FROM secondary_checking
    UNION
    SELECT financial_year FROM credit_card
    UNION
    SELECT financial_year FROM payroll
    UNION
    SELECT financial_year FROM payroll_bc
)
SELECT
    y.financial_year,

    m.sales_revenue,
    m.total_cogs,
    m.operating_expenses,

    m.sales_revenue - m.total_cogs
        AS recorded_gross_profit,

    ROUND(
        100.0 * (m.sales_revenue - m.total_cogs)
        / NULLIF(m.sales_revenue, 0),
        2
    ) AS recorded_gross_margin_percentage,

    m.sales_revenue - m.total_cogs - m.operating_expenses
        AS recorded_operating_surplus,

    m.main_checking_net_cash_flow,

    s.incoming_transfers,
    s.payroll_outflows,
    s.secondary_net_cash_flow,

    ROUND(
        100.0 * s.incoming_transfers
        / NULLIF(s.payroll_outflows, 0),
        2
    ) AS payroll_funding_coverage_percentage,

    c.card_purchases,
    c.card_payments,

    c.card_purchases - c.card_payments
        AS card_purchase_payment_difference,

    ROUND(
        100.0 * c.card_payments
        / NULLIF(c.card_purchases, 0),
        2
    ) AS card_payment_coverage_percentage,

    p.payroll_records,
    p.total_payroll_compensation,

    b.payroll_bc_records,
    b.payroll_bc_gross_pay,
    b.payroll_bc_net_pay,

    b.payroll_bc_gross_pay - b.payroll_bc_net_pay
        AS payroll_bc_gross_to_net_difference

FROM financial_years y
LEFT JOIN main_checking m
    ON y.financial_year = m.financial_year
LEFT JOIN secondary_checking s
    ON y.financial_year = s.financial_year
LEFT JOIN credit_card c
    ON y.financial_year = c.financial_year
LEFT JOIN payroll p
    ON y.financial_year = p.financial_year
LEFT JOIN payroll_bc b
    ON y.financial_year = b.financial_year
ORDER BY y.financial_year;


-- ============================================================
-- END OF DAY 2
-- ============================================================

-- ============================================================
-- DAY 3: BANK & CREDIT CARD RECONCILIATION
-- ============================================================


-- ============================================================
-- Query 31: Account-Level Reconciliation Summary
-- ============================================================

WITH transactions AS (
    SELECT
        'Main Checking' AS account_name,
        type,
        amount
    FROM checking_account_main

    UNION ALL

    SELECT
        'Secondary Checking',
        type,
        amount
    FROM checking_account_secondary

    UNION ALL

    SELECT
        'Credit Card',
        type,
        amount
    FROM credit_card_account
)
SELECT
    account_name,
    COUNT(*) AS total_transactions,
    COUNT(*) FILTER (
        WHERE type = 'Credit'
    ) AS credit_transactions,
    COUNT(*) FILTER (
        WHERE type = 'Debit'
    ) AS debit_transactions,
    SUM(CASE WHEN type = 'Credit'
        THEN amount ELSE 0 END) AS total_credits,
    SUM(CASE WHEN type = 'Debit'
        THEN amount ELSE 0 END) AS total_debits,
    SUM(
        CASE
            WHEN account_name = 'Credit Card'
                 AND type = 'Debit' THEN amount
            WHEN account_name = 'Credit Card'
                 AND type = 'Credit' THEN -amount
            WHEN type = 'Credit' THEN amount
            WHEN type = 'Debit' THEN -amount
        END
    ) AS net_account_activity
FROM transactions
GROUP BY account_name
ORDER BY account_name;


-- ============================================================
-- Query 32: Opening and Closing Balance Validation
-- ============================================================

WITH transactions AS (
    SELECT
        'Main Checking' AS account_name,
        date,
        transaction_id,
        balance,
        CASE
            WHEN type = 'Credit' THEN amount
            WHEN type = 'Debit' THEN -amount
        END AS signed_amount
    FROM checking_account_main

    UNION ALL

    SELECT
        'Secondary Checking',
        date,
        transaction_id,
        balance,
        CASE
            WHEN type = 'Credit' THEN amount
            WHEN type = 'Debit' THEN -amount
        END
    FROM checking_account_secondary

    UNION ALL

    SELECT
        'Credit Card',
        date,
        transaction_id,
        balance,
        CASE
            WHEN type = 'Debit' THEN amount
            WHEN type = 'Credit' THEN -amount
        END
    FROM credit_card_account
),
summary AS (
    SELECT
        account_name,
        MIN(date) AS first_transaction_date,
        MAX(date) AS last_transaction_date,
        FIRST(
            balance - signed_amount
            ORDER BY date, transaction_id
        ) AS inferred_opening_balance,
        SUM(signed_amount) AS net_account_activity,
        LAST(
            balance ORDER BY date, transaction_id
        ) AS recorded_closing_balance
    FROM transactions
    GROUP BY account_name
)
SELECT
    *,
    inferred_opening_balance + net_account_activity
        AS expected_closing_balance,
    recorded_closing_balance -
        (inferred_opening_balance + net_account_activity)
        AS balance_difference,
    CASE
        WHEN recorded_closing_balance =
             inferred_opening_balance + net_account_activity
        THEN 'Balanced'
        ELSE 'Requires Investigation'
    END AS reconciliation_status
FROM summary
ORDER BY account_name;


-- ============================================================
-- Query 33: Main Checking Running Balance Reconciliation
-- ============================================================

WITH balance_validation AS (
    SELECT
        date,
        transaction_id,
        description,
        category,
        type,
        amount,
        balance AS recorded_balance,
        LAG(balance) OVER (
            ORDER BY date, transaction_id
        ) AS previous_balance,
        CASE
            WHEN type = 'Credit' THEN amount
            WHEN type = 'Debit' THEN -amount
        END AS signed_amount
    FROM checking_account_main
),
reconciliation AS (
    SELECT
        *,
        previous_balance + signed_amount
            AS expected_balance
    FROM balance_validation
)
SELECT
    COUNT(*) AS total_transactions,
    COUNT(*) FILTER (
        WHERE previous_balance IS NULL
    ) AS opening_transactions,
    COUNT(*) FILTER (
        WHERE previous_balance IS NOT NULL
    ) AS validated_transactions,
    COUNT(*) FILTER (
        WHERE recorded_balance = expected_balance
    ) AS matched_transactions,
    COUNT(*) FILTER (
        WHERE recorded_balance <> expected_balance
    ) AS mismatched_transactions,
    COALESCE(
        SUM(ABS(recorded_balance - expected_balance)), 0
    ) AS total_absolute_balance_difference,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE recorded_balance = expected_balance
        ) /
        NULLIF(COUNT(*) FILTER (
            WHERE previous_balance IS NOT NULL
        ), 0), 2
    ) AS reconciliation_rate_percentage
FROM reconciliation;


-- ============================================================
-- Query 34: Secondary Checking Running Balance Reconciliation
-- ============================================================

WITH balance_validation AS (
    SELECT
        date,
        transaction_id,
        category,
        type,
        amount,
        balance AS recorded_balance,
        LAG(balance) OVER (
            ORDER BY date, transaction_id
        ) AS previous_balance,
        CASE
            WHEN type = 'Credit' THEN amount
            WHEN type = 'Debit' THEN -amount
        END AS signed_amount
    FROM checking_account_secondary
),
reconciliation AS (
    SELECT
        *,
        previous_balance + signed_amount
            AS expected_balance
    FROM balance_validation
)
SELECT
    COUNT(*) AS total_transactions,
    COUNT(*) FILTER (
        WHERE previous_balance IS NULL
    ) AS opening_transactions,
    COUNT(*) FILTER (
        WHERE previous_balance IS NOT NULL
    ) AS validated_transactions,
    COUNT(*) FILTER (
        WHERE recorded_balance = expected_balance
    ) AS matched_transactions,
    COUNT(*) FILTER (
        WHERE recorded_balance <> expected_balance
    ) AS mismatched_transactions,
    COALESCE(
        SUM(ABS(recorded_balance - expected_balance)), 0
    ) AS total_absolute_balance_difference,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE recorded_balance = expected_balance
        ) /
        NULLIF(COUNT(*) FILTER (
            WHERE previous_balance IS NOT NULL
        ), 0), 2
    ) AS reconciliation_rate_percentage
FROM reconciliation;


-- ============================================================
-- Query 35: Credit Card Running Balance Reconciliation
-- ============================================================

WITH balance_validation AS (
    SELECT
        date,
        transaction_id,
        vendor,
        category,
        type,
        amount,
        balance AS recorded_balance,
        LAG(balance) OVER (
            ORDER BY date, transaction_id
        ) AS previous_balance,
        CASE
            WHEN type = 'Debit' THEN amount
            WHEN type = 'Credit' THEN -amount
        END AS signed_amount
    FROM credit_card_account
),
reconciliation AS (
    SELECT
        *,
        previous_balance + signed_amount
            AS expected_balance
    FROM balance_validation
)
SELECT
    COUNT(*) AS total_transactions,
    COUNT(*) FILTER (
        WHERE previous_balance IS NULL
    ) AS opening_transactions,
    COUNT(*) FILTER (
        WHERE previous_balance IS NOT NULL
    ) AS validated_transactions,
    COUNT(*) FILTER (
        WHERE recorded_balance = expected_balance
    ) AS matched_transactions,
    COUNT(*) FILTER (
        WHERE recorded_balance <> expected_balance
    ) AS mismatched_transactions,
    COALESCE(
        SUM(ABS(recorded_balance - expected_balance)), 0
    ) AS total_absolute_balance_difference,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE recorded_balance = expected_balance
        ) /
        NULLIF(COUNT(*) FILTER (
            WHERE previous_balance IS NOT NULL
        ), 0), 2
    ) AS reconciliation_rate_percentage
FROM reconciliation;


-- ============================================================
-- Query 36: Detailed Balance Discrepancy Identification
-- ============================================================

WITH transactions AS (
    SELECT
        'Main Checking' AS account_name,
        date,
        transaction_id,
        description AS transaction_description,
        category,
        type,
        amount,
        balance,
        CASE
            WHEN type = 'Credit' THEN amount
            WHEN type = 'Debit' THEN -amount
        END AS signed_amount
    FROM checking_account_main

    UNION ALL

    SELECT
        'Secondary Checking',
        date,
        transaction_id,
        description,
        category,
        type,
        amount,
        balance,
        CASE
            WHEN type = 'Credit' THEN amount
            WHEN type = 'Debit' THEN -amount
        END
    FROM checking_account_secondary

    UNION ALL

    SELECT
        'Credit Card',
        date,
        transaction_id,
        vendor,
        category,
        type,
        amount,
        balance,
        CASE
            WHEN type = 'Debit' THEN amount
            WHEN type = 'Credit' THEN -amount
        END
    FROM credit_card_account
),
validation AS (
    SELECT
        *,
        LAG(balance) OVER (
            PARTITION BY account_name
            ORDER BY date, transaction_id
        ) AS previous_balance,
        COUNT(*) OVER (
            PARTITION BY account_name, date
        ) AS same_day_transactions
    FROM transactions
),
reconciliation AS (
    SELECT
        *,
        previous_balance + signed_amount
            AS expected_balance
    FROM validation
)
SELECT
    account_name,
    date,
    transaction_id,
    transaction_description,
    category,
    type,
    amount,
    previous_balance,
    expected_balance,
    balance AS recorded_balance,
    balance - expected_balance AS balance_difference,
    ABS(balance - expected_balance) AS absolute_difference,
    same_day_transactions,
    CASE
        WHEN same_day_transactions > 1
            THEN 'Verify Transaction Sequence'
        ELSE 'Investigate Balance Difference'
    END AS review_status
FROM reconciliation
WHERE previous_balance IS NOT NULL
    AND balance <> expected_balance
ORDER BY absolute_difference DESC, account_name, date;


-- ============================================================
-- Query 37: Cross-Account Transaction ID Validation
-- ============================================================

WITH transactions AS (
    SELECT
        'Main Checking' AS account_name,
        transaction_id,
        date,
        amount
    FROM checking_account_main

    UNION ALL

    SELECT
        'Secondary Checking',
        transaction_id,
        date,
        amount
    FROM checking_account_secondary

    UNION ALL

    SELECT
        'Credit Card',
        transaction_id,
        date,
        amount
    FROM credit_card_account
)
SELECT
    transaction_id,
    COUNT(*) AS total_occurrences,
    COUNT(DISTINCT account_name) AS distinct_accounts,
    STRING_AGG(
        DISTINCT account_name, ', '
        ORDER BY account_name
    ) AS associated_accounts,
    MIN(date) AS earliest_transaction_date,
    MAX(date) AS latest_transaction_date,
    MIN(amount) AS minimum_amount,
    MAX(amount) AS maximum_amount
FROM transactions
GROUP BY transaction_id
HAVING COUNT(DISTINCT account_name) > 1
ORDER BY total_occurrences DESC, transaction_id;


-- ============================================================
-- Query 38: Potential Duplicate Financial Transactions
-- ============================================================

WITH transactions AS (
    SELECT
        'Main Checking' AS account_name,
        date,
        transaction_id,
        description AS transaction_description,
        category,
        type,
        amount
    FROM checking_account_main

    UNION ALL

    SELECT
        'Secondary Checking',
        date,
        transaction_id,
        description,
        category,
        type,
        amount
    FROM checking_account_secondary

    UNION ALL

    SELECT
        'Credit Card',
        date,
        transaction_id,
        vendor,
        category,
        type,
        amount
    FROM credit_card_account
)
SELECT
    account_name,
    date,
    transaction_description,
    category,
    type,
    amount,
    COUNT(*) AS duplicate_candidate_count,
    COUNT(DISTINCT transaction_id)
        AS distinct_transaction_ids,
    STRING_AGG(
        transaction_id, ', '
        ORDER BY transaction_id
    ) AS associated_transaction_ids,
    SUM(amount) AS combined_transaction_amount,
    (COUNT(*) - 1) * amount
        AS potential_duplicate_amount
FROM transactions
GROUP BY
    account_name,
    date,
    transaction_description,
    category,
    type,
    amount
HAVING COUNT(*) > 1
ORDER BY potential_duplicate_amount DESC;


-- ============================================================
-- Query 39: Secondary Checking Transfer Analysis
-- ============================================================

SELECT
    EXTRACT(YEAR FROM date) AS financial_year,
    COUNT(*) AS transfer_transactions,
    SUM(amount) AS total_incoming_transfers,
    ROUND(AVG(amount), 2) AS average_transfer_amount,
    MIN(amount) AS minimum_transfer_amount,
    MAX(amount) AS maximum_transfer_amount,
    MIN(date) AS first_transfer_date,
    MAX(date) AS last_transfer_date,
    COUNT(DISTINCT DATE_TRUNC('month', date))
        AS months_with_transfers
FROM checking_account_secondary
WHERE type = 'Credit'
    AND category = 'Transfer'
GROUP BY financial_year
ORDER BY financial_year;


-- ============================================================
-- Query 40: Exact-Date Inter-Account Transfer Matching
-- ============================================================

WITH incoming_transfers AS (
    SELECT
        transaction_id,
        date,
        amount
    FROM checking_account_secondary
    WHERE type = 'Credit'
        AND category = 'Transfer'
),
candidate_matches AS (
    SELECT
        s.transaction_id AS secondary_transaction_id,
        s.date AS transfer_date,
        s.amount AS transfer_amount,
        m.transaction_id AS main_transaction_id,
        m.description AS main_description,
        m.category AS main_category,
        COUNT(m.transaction_id) OVER (
            PARTITION BY s.transaction_id
        ) AS candidate_count,
        COUNT(s.transaction_id) OVER (
            PARTITION BY m.transaction_id
        ) AS source_reuse_count
    FROM incoming_transfers s
    LEFT JOIN checking_account_main m
        ON s.date = m.date
        AND s.amount = m.amount
        AND m.type = 'Debit'
)
SELECT
    secondary_transaction_id,
    transfer_date,
    transfer_amount,
    main_transaction_id,
    main_description,
    main_category,
    candidate_count,
    CASE
        WHEN main_transaction_id IS NULL
            THEN 'No Exact-Date Candidate'
        WHEN candidate_count > 1 OR source_reuse_count > 1
            THEN 'Ambiguous Candidates'
        ELSE 'Unique Exact-Date Candidate'
    END AS matching_status
FROM candidate_matches
ORDER BY transfer_date, secondary_transaction_id;


-- ============================================================
-- Query 41: Flexible-Date Inter-Account Transfer Matching
-- Matching tolerance: +/- 3 calendar days
-- ============================================================

WITH incoming_transfers AS (
    SELECT
        transaction_id,
        date,
        amount
    FROM checking_account_secondary
    WHERE type = 'Credit'
        AND category = 'Transfer'
),
candidate_matches AS (
    SELECT
        s.transaction_id AS secondary_transaction_id,
        s.date AS secondary_transfer_date,
        s.amount AS transfer_amount,
        m.transaction_id AS main_transaction_id,
        m.date AS main_transaction_date,
        m.description AS main_description,
        m.category AS main_category,
        ABS(DATE_DIFF('day', m.date, s.date))
            AS date_difference_days,
        COUNT(m.transaction_id) OVER (
            PARTITION BY s.transaction_id
        ) AS candidate_count,
        COUNT(s.transaction_id) OVER (
            PARTITION BY m.transaction_id
        ) AS source_reuse_count
    FROM incoming_transfers s
    LEFT JOIN checking_account_main m
        ON s.amount = m.amount
        AND m.type = 'Debit'
        AND ABS(DATE_DIFF('day', m.date, s.date)) <= 3
)
SELECT
    *,
    CASE
        WHEN main_transaction_id IS NULL
            THEN 'Unmatched Transfer'
        WHEN candidate_count > 1 OR source_reuse_count > 1
            THEN 'Ambiguous Candidates'
        WHEN date_difference_days = 0
            THEN 'Unique Exact-Date Candidate'
        ELSE 'Unique Flexible-Date Candidate'
    END AS matching_status
FROM candidate_matches
ORDER BY secondary_transfer_date, date_difference_days;


-- ============================================================
-- Query 42: Credit Card Payment Reconciliation
-- Matching tolerance: exact amount and +/- 3 calendar days
-- ============================================================

WITH bank_debits AS (
    SELECT
        'Main Checking' AS bank_account,
        transaction_id,
        date,
        description,
        category,
        amount
    FROM checking_account_main
    WHERE type = 'Debit'

    UNION ALL

    SELECT
        'Secondary Checking',
        transaction_id,
        date,
        description,
        category,
        amount
    FROM checking_account_secondary
    WHERE type = 'Debit'
),
card_payments AS (
    SELECT
        transaction_id,
        date,
        vendor,
        amount
    FROM credit_card_account
    WHERE type = 'Credit'
        AND category = 'Payment'
),
candidate_matches AS (
    SELECT
        c.transaction_id AS card_transaction_id,
        c.date AS card_payment_date,
        c.vendor,
        c.amount AS card_payment_amount,
        b.bank_account,
        b.transaction_id AS bank_transaction_id,
        b.date AS bank_transaction_date,
        b.description AS bank_description,
        b.category AS bank_category,
        b.amount AS bank_payment_amount,
        ABS(DATE_DIFF('day', b.date, c.date))
            AS date_difference_days,
        COUNT(b.transaction_id) OVER (
            PARTITION BY c.transaction_id
        ) AS candidate_count,
        COUNT(c.transaction_id) OVER (
            PARTITION BY b.bank_account, b.transaction_id
        ) AS bank_transaction_reuse_count
    FROM card_payments c
    LEFT JOIN bank_debits b
        ON c.amount = b.amount
        AND ABS(DATE_DIFF('day', b.date, c.date)) <= 3
)
SELECT
    *,
    CASE
        WHEN bank_transaction_id IS NULL
            THEN 'Unmatched Payment'
        WHEN candidate_count > 1
             OR bank_transaction_reuse_count > 1
            THEN 'Ambiguous Candidates'
        WHEN date_difference_days = 0
            THEN 'Unique Exact-Date Candidate'
        ELSE 'Unique Flexible-Date Candidate'
    END AS reconciliation_status
FROM candidate_matches
ORDER BY card_payment_date, date_difference_days;


-- ============================================================
-- Query 43: Unmatched Credit Card Payment Identification
-- ============================================================

WITH bank_debits AS (
    SELECT date, amount
    FROM checking_account_main
    WHERE type = 'Debit'

    UNION ALL

    SELECT date, amount
    FROM checking_account_secondary
    WHERE type = 'Debit'
),
payment_validation AS (
    SELECT
        c.transaction_id,
        c.date AS payment_date,
        c.vendor,
        c.amount AS payment_amount,
        CASE
            WHEN EXISTS (
                SELECT 1
                FROM bank_debits b
                WHERE b.amount = c.amount
                    AND ABS(
                        DATE_DIFF('day', b.date, c.date)
                    ) <= 3
            )
            THEN 'Candidate Available'
            ELSE 'Unmatched Payment'
        END AS matching_status
    FROM credit_card_account c
    WHERE c.type = 'Credit'
        AND c.category = 'Payment'
)
SELECT
    EXTRACT(YEAR FROM payment_date) AS financial_year,
    COUNT(*) AS total_card_payments,
    SUM(payment_amount) AS total_payment_amount,
    COUNT(*) FILTER (
        WHERE matching_status = 'Candidate Available'
    ) AS payments_with_candidates,
    SUM(CASE
        WHEN matching_status = 'Candidate Available'
        THEN payment_amount ELSE 0
    END) AS candidate_payment_amount,
    COUNT(*) FILTER (
        WHERE matching_status = 'Unmatched Payment'
    ) AS unmatched_payments,
    SUM(CASE
        WHEN matching_status = 'Unmatched Payment'
        THEN payment_amount ELSE 0
    END) AS unmatched_payment_amount,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE matching_status = 'Candidate Available'
        ) / NULLIF(COUNT(*), 0), 2
    ) AS candidate_coverage_percentage
FROM payment_validation
GROUP BY financial_year
ORDER BY financial_year;


-- ============================================================
-- Query 44: Monthly Credit Card Balance Reconciliation
-- ============================================================

WITH monthly_activity AS (
    SELECT
        DATE_TRUNC('month', date)::DATE AS financial_month,
        FIRST(
            balance -
            CASE
                WHEN type = 'Debit' THEN amount
                WHEN type = 'Credit' THEN -amount
            END
            ORDER BY date, transaction_id
        ) AS inferred_opening_balance,
        SUM(CASE WHEN type = 'Debit'
            THEN amount ELSE 0 END) AS total_purchases,
        SUM(CASE WHEN type = 'Credit'
            THEN amount ELSE 0 END) AS total_payments,
        LAST(
            balance ORDER BY date, transaction_id
        ) AS recorded_closing_balance
    FROM credit_card_account
    GROUP BY financial_month
),
monthly_reconciliation AS (
    SELECT
        *,
        LAG(recorded_closing_balance) OVER (
            ORDER BY financial_month
        ) AS previous_month_closing_balance
    FROM monthly_activity
),
expected_balances AS (
    SELECT
        *,
        COALESCE(
            previous_month_closing_balance,
            inferred_opening_balance
        ) AS opening_balance,
        COALESCE(
            previous_month_closing_balance,
            inferred_opening_balance
        ) + total_purchases - total_payments
            AS expected_closing_balance
    FROM monthly_reconciliation
)
SELECT
    financial_month,
    opening_balance,
    total_purchases,
    total_payments,
    expected_closing_balance,
    recorded_closing_balance,
    recorded_closing_balance - expected_closing_balance
        AS reconciliation_difference,
    CASE
        WHEN recorded_closing_balance = expected_closing_balance
            THEN 'Balanced'
        ELSE 'Balance Discrepancy'
    END AS reconciliation_status
FROM expected_balances
ORDER BY financial_month;


-- ============================================================
-- Query 45: Financial Reconciliation Scorecard
-- ============================================================

WITH transactions AS (
    SELECT
        'Main Checking' AS account_name,
        date,
        transaction_id,
        balance,
        CASE
            WHEN type = 'Credit' THEN amount
            WHEN type = 'Debit' THEN -amount
        END AS signed_amount
    FROM checking_account_main

    UNION ALL

    SELECT
        'Secondary Checking',
        date,
        transaction_id,
        balance,
        CASE
            WHEN type = 'Credit' THEN amount
            WHEN type = 'Debit' THEN -amount
        END
    FROM checking_account_secondary

    UNION ALL

    SELECT
        'Credit Card',
        date,
        transaction_id,
        balance,
        CASE
            WHEN type = 'Debit' THEN amount
            WHEN type = 'Credit' THEN -amount
        END
    FROM credit_card_account
),
validation AS (
    SELECT
        *,
        LAG(balance) OVER (
            PARTITION BY account_name
            ORDER BY date, transaction_id
        ) AS previous_balance
    FROM transactions
),
reconciliation AS (
    SELECT
        *,
        previous_balance + signed_amount
            AS expected_balance
    FROM validation
),
scorecard AS (
    SELECT
        account_name,
        COUNT(*) AS total_transactions,
        COUNT(*) FILTER (
            WHERE previous_balance IS NULL
        ) AS opening_transactions,
        COUNT(*) FILTER (
            WHERE previous_balance IS NOT NULL
        ) AS validated_transactions,
        COUNT(*) FILTER (
            WHERE balance = expected_balance
        ) AS matched_transactions,
        COUNT(*) FILTER (
            WHERE balance <> expected_balance
        ) AS mismatched_transactions,
        COALESCE(
            SUM(ABS(balance - expected_balance)), 0
        ) AS total_absolute_balance_difference
    FROM reconciliation
    GROUP BY account_name
),
combined_scorecard AS (
    SELECT * FROM scorecard

    UNION ALL

    SELECT
        'Overall',
        SUM(total_transactions),
        SUM(opening_transactions),
        SUM(validated_transactions),
        SUM(matched_transactions),
        SUM(mismatched_transactions),
        SUM(total_absolute_balance_difference)
    FROM scorecard
)
SELECT
    *,
    ROUND(
        100.0 * matched_transactions /
        NULLIF(validated_transactions, 0), 2
    ) AS reconciliation_rate_percentage,
    CASE
        WHEN validated_transactions = 0
            THEN 'Insufficient Transactions'
        WHEN matched_transactions = validated_transactions
            THEN 'Fully Balanced'
        WHEN matched_transactions * 1.0 /
             validated_transactions >= 0.95
            THEN 'Minor Exceptions - Review Required'
        WHEN matched_transactions * 1.0 /
             validated_transactions >= 0.80
            THEN 'Moderate Exceptions - Review Required'
        ELSE 'Critical Review Required'
    END AS reconciliation_status
FROM combined_scorecard
ORDER BY
    CASE WHEN account_name = 'Overall' THEN 1 ELSE 0 END,
    account_name;


-- ============================================================
-- END OF DAY 3
-- ============================================================

-- ============================================================
-- DAY 4: PAYROLL ANALYTICS & RECONCILIATION
-- Queries 46-60
-- ============================================================


-- ============================================================
-- QUERY 46: Payroll Overview
-- ============================================================

SELECT
    'Gusto Payroll' AS payroll_source,
    COUNT(*) AS total_records,
    COUNT(DISTINCT employee_id) AS unique_payees,
    COUNT(DISTINCT pay_date) AS payroll_dates,
    MIN(pay_date) AS first_payroll_date,
    MAX(pay_date) AS last_payroll_date,
    ROUND(SUM(amount), 2) AS total_recorded_payments
FROM gusto_payroll

UNION ALL

SELECT
    'Gusto Payroll BC',
    COUNT(*),
    COUNT(DISTINCT employee_id),
    COUNT(DISTINCT pay_date),
    MIN(pay_date),
    MAX(pay_date),
    ROUND(SUM(net_pay), 2)
FROM gusto_payroll_bc;


-- ============================================================
-- QUERY 47: Annual Payroll Expenditure and YoY Growth
-- ============================================================

WITH annual_payroll AS (
    SELECT
        YEAR(pay_date) AS payroll_year,
        COUNT(*) AS payment_records,
        COUNT(DISTINCT employee_id) AS unique_payees,
        SUM(amount) AS total_payroll
    FROM gusto_payroll
    GROUP BY YEAR(pay_date)
),
growth_analysis AS (
    SELECT
        *,
        LAG(total_payroll) OVER (
            ORDER BY payroll_year
        ) AS previous_year_payroll
    FROM annual_payroll
)
SELECT
    payroll_year,
    payment_records,
    unique_payees,
    total_payroll,
    previous_year_payroll,
    total_payroll - previous_year_payroll
        AS annual_payroll_change,
    ROUND(
        100.0 * (total_payroll - previous_year_payroll)
        / NULLIF(previous_year_payroll, 0),
        2
    ) AS yoy_growth_percentage
FROM growth_analysis
ORDER BY payroll_year;


-- ============================================================
-- QUERY 48: Monthly Payroll Trends
-- ============================================================

WITH monthly_payroll AS (
    SELECT
        DATE_TRUNC('month', pay_date)::DATE AS payroll_month,
        COUNT(*) AS payment_records,
        COUNT(DISTINCT employee_id) AS unique_payees,
        SUM(amount) AS total_payroll,
        ROUND(AVG(amount), 2) AS average_payment
    FROM gusto_payroll
    GROUP BY 1
)
SELECT
    *,
    ROUND(
        AVG(total_payroll) OVER (
            ORDER BY payroll_month
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ),
        2
    ) AS rolling_3_observed_month_average
FROM monthly_payroll
ORDER BY payroll_month;


-- ============================================================
-- QUERY 49: Employee-Level Compensation Analysis
-- ============================================================

SELECT
    employee_id,
    role,
    COUNT(*) AS payment_count,
    MIN(pay_date) AS first_payment_date,
    MAX(pay_date) AS last_payment_date,
    SUM(amount) AS total_compensation,
    ROUND(AVG(amount), 2) AS average_payment,
    MIN(amount) AS minimum_payment,
    MAX(amount) AS maximum_payment,
    ROUND(
        100.0 * SUM(amount)
        / NULLIF(
            (SELECT SUM(amount) FROM gusto_payroll), 0
        ),
        2
    ) AS payroll_share_percentage
FROM gusto_payroll
GROUP BY employee_id, role
ORDER BY total_compensation DESC;


-- ============================================================
-- QUERY 50: Role-Wise Compensation Analysis
-- ============================================================

SELECT
    role,
    COUNT(DISTINCT employee_id) AS unique_payees,
    COUNT(*) AS payment_records,
    SUM(amount) AS total_compensation,
    ROUND(AVG(amount), 2) AS average_payment,
    ROUND(
        SUM(amount) * 1.0
        / NULLIF(COUNT(DISTINCT employee_id), 0),
        2
    ) AS average_compensation_per_payee,
    ROUND(
        100.0 * SUM(amount)
        / NULLIF(
            (SELECT SUM(amount) FROM gusto_payroll), 0
        ),
        2
    ) AS payroll_share_percentage
FROM gusto_payroll
GROUP BY role
ORDER BY total_compensation DESC;


-- ============================================================
-- QUERY 51: Employee vs Contractor Payment Analysis
-- ============================================================

SELECT
    YEAR(pay_date) AS payroll_year,
    type AS payment_type,
    COUNT(DISTINCT employee_id) AS unique_payees,
    COUNT(*) AS payment_records,
    SUM(amount) AS total_payments,
    ROUND(AVG(amount), 2) AS average_payment,
    ROUND(
        100.0 * SUM(amount)
        / NULLIF(
            SUM(SUM(amount)) OVER (
                PARTITION BY YEAR(pay_date)
            ), 0
        ),
        2
    ) AS annual_payroll_share_percentage
FROM gusto_payroll
GROUP BY YEAR(pay_date), type
ORDER BY payroll_year, total_payments DESC;


-- ============================================================
-- QUERY 52: BC Payroll Annual Financial Summary
-- ============================================================

SELECT
    YEAR(pay_date) AS payroll_year,
    COUNT(*) AS payroll_records,
    COUNT(DISTINCT employee_id) AS unique_payees,
    COUNT(DISTINCT pay_date) AS payroll_dates,
    ROUND(SUM(gross_pay), 2) AS total_gross_pay,
    ROUND(SUM(net_pay), 2) AS total_net_pay,
    ROUND(SUM(gross_pay - net_pay), 2)
        AS gross_to_net_difference,
    ROUND(SUM(tips), 2) AS total_tips,
    ROUND(SUM(travel_reimbursement), 2)
        AS total_travel_reimbursement,
    ROUND(SUM(employer_cpp), 2) AS total_employer_cpp,
    ROUND(SUM(employer_ei), 2) AS total_employer_ei,
    ROUND(
        100.0 * SUM(net_pay)
        / NULLIF(SUM(gross_pay), 0),
        2
    ) AS net_to_gross_percentage
FROM gusto_payroll_bc
GROUP BY YEAR(pay_date)
ORDER BY payroll_year;


-- ============================================================
-- QUERY 53: BC Payroll Monthly Trends
-- ============================================================

WITH monthly_bc_payroll AS (
    SELECT
        DATE_TRUNC('month', pay_date)::DATE AS payroll_month,
        COUNT(*) AS payroll_records,
        COUNT(DISTINCT employee_id) AS unique_payees,
        ROUND(SUM(gross_pay), 2) AS gross_payroll,
        ROUND(SUM(net_pay), 2) AS net_payroll,
        ROUND(SUM(gross_pay - net_pay), 2)
            AS gross_to_net_difference
    FROM gusto_payroll_bc
    GROUP BY 1
)
SELECT
    *,
    ROUND(
        gross_payroll - LAG(gross_payroll) OVER (
            ORDER BY payroll_month
        ),
        2
    ) AS monthly_gross_payroll_change,
    ROUND(
        100.0 * (
            gross_payroll - LAG(gross_payroll) OVER (
                ORDER BY payroll_month
            )
        ) / NULLIF(
            LAG(gross_payroll) OVER (
                ORDER BY payroll_month
            ), 0
        ),
        2
    ) AS monthly_growth_percentage
FROM monthly_bc_payroll
ORDER BY payroll_month;


-- ============================================================
-- QUERY 54: BC Employee Compensation Analysis
-- ============================================================

SELECT
    employee_id,
    role,
    COUNT(*) AS payroll_records,
    ROUND(SUM(gross_pay), 2) AS total_gross_pay,
    ROUND(SUM(net_pay), 2) AS total_net_pay,
    ROUND(AVG(gross_pay), 2) AS average_gross_pay,
    ROUND(AVG(net_pay), 2) AS average_net_pay,
    ROUND(SUM(tips), 2) AS total_tips,
    ROUND(SUM(travel_reimbursement), 2)
        AS total_travel_reimbursement,
    ROUND(
        100.0 * SUM(gross_pay)
        / NULLIF(
            (SELECT SUM(gross_pay) FROM gusto_payroll_bc),
            0
        ),
        2
    ) AS gross_payroll_share_percentage
FROM gusto_payroll_bc
GROUP BY employee_id, role
ORDER BY total_gross_pay DESC;


-- ============================================================
-- QUERY 55: Payroll Tax and Deduction Analysis
-- ============================================================

WITH deductions AS (
    SELECT
        'Federal Tax' AS deduction_type,
        SUM(federal_tax) AS total_amount
    FROM gusto_payroll_bc

    UNION ALL

    SELECT 'Provincial Tax', SUM(provincial_tax)
    FROM gusto_payroll_bc

    UNION ALL

    SELECT 'Employee CPP', SUM(cpp)
    FROM gusto_payroll_bc

    UNION ALL

    SELECT 'Employee EI', SUM(ei)
    FROM gusto_payroll_bc

    UNION ALL

    SELECT 'Other Deductions', SUM(other_deductions)
    FROM gusto_payroll_bc
)
SELECT
    deduction_type,
    ROUND(total_amount, 2) AS total_amount,
    ROUND(
        100.0 * total_amount
        / NULLIF(SUM(total_amount) OVER (), 0),
        2
    ) AS deduction_share_percentage
FROM deductions
ORDER BY total_amount DESC;


-- ============================================================
-- QUERY 56: Employer Payroll Cost Analysis
-- ============================================================

SELECT
    YEAR(pay_date) AS payroll_year,
    role,
    COUNT(DISTINCT employee_id) AS unique_payees,
    ROUND(SUM(gross_pay), 2) AS gross_payroll,
    ROUND(SUM(employer_cpp), 2) AS employer_cpp,
    ROUND(SUM(employer_ei), 2) AS employer_ei,
    ROUND(
        SUM(employer_cpp + employer_ei),
        2
    ) AS total_employer_contributions,
    ROUND(
        SUM(gross_pay + employer_cpp + employer_ei),
        2
    ) AS estimated_base_employer_cost,
    ROUND(
        100.0 * SUM(employer_cpp + employer_ei)
        / NULLIF(SUM(gross_pay), 0),
        2
    ) AS employer_contribution_percentage
FROM gusto_payroll_bc
GROUP BY YEAR(pay_date), role
ORDER BY payroll_year, estimated_base_employer_cost DESC;


-- ============================================================
-- QUERY 57: Gross-to-Net Payroll Reconciliation
-- Evaluate alternative treatments of tips and reimbursements
-- ============================================================

WITH payroll_calculation AS (
    SELECT
        employee_id,
        pay_date,
        role,
        gross_pay,
        net_pay,
        tips,
        travel_reimbursement,
        federal_tax
            + provincial_tax
            + cpp
            + ei
            + other_deductions AS total_deductions
    FROM gusto_payroll_bc
),
reconciliation AS (
    SELECT
        *,
        ROUND(
            gross_pay - total_deductions,
            2
        ) AS expected_net_base,
        ROUND(
            gross_pay - total_deductions + tips,
            2
        ) AS expected_net_with_tips,
        ROUND(
            gross_pay - total_deductions
            + travel_reimbursement,
            2
        ) AS expected_net_with_reimbursement,
        ROUND(
            gross_pay - total_deductions
            + tips + travel_reimbursement,
            2
        ) AS expected_net_with_both
    FROM payroll_calculation
),
classified AS (
    SELECT
        *,
        CASE
            WHEN ABS(expected_net_base - net_pay) <= 0.01
                THEN 'Base Formula Match'
            WHEN ABS(expected_net_with_tips - net_pay) <= 0.01
                THEN 'Tips Formula Match'
            WHEN ABS(
                expected_net_with_reimbursement - net_pay
            ) <= 0.01
                THEN 'Reimbursement Formula Match'
            WHEN ABS(expected_net_with_both - net_pay) <= 0.01
                THEN 'Tips and Reimbursement Match'
            ELSE 'Unreconciled'
        END AS reconciliation_status,
        LEAST(
            ABS(expected_net_base - net_pay),
            ABS(expected_net_with_tips - net_pay),
            ABS(expected_net_with_reimbursement - net_pay),
            ABS(expected_net_with_both - net_pay)
        ) AS minimum_absolute_difference
    FROM reconciliation
)
SELECT
    reconciliation_status,
    COUNT(*) AS payroll_records,
    ROUND(SUM(gross_pay), 2) AS total_gross_pay,
    ROUND(SUM(net_pay), 2) AS total_recorded_net_pay,
    ROUND(
        SUM(minimum_absolute_difference), 2
    ) AS total_minimum_absolute_difference,
    ROUND(
        MAX(minimum_absolute_difference), 2
    ) AS maximum_minimum_difference,
    ROUND(
        100.0 * COUNT(*)
        / SUM(COUNT(*)) OVER (),
        2
    ) AS record_share_percentage
FROM classified
GROUP BY reconciliation_status
ORDER BY payroll_records DESC;


-- ============================================================
-- QUERY 58: Payroll Deduction Rate Analysis by Role
-- ============================================================

SELECT
    role,
    COUNT(DISTINCT employee_id) AS unique_payees,
    COUNT(*) AS payroll_records,
    ROUND(SUM(gross_pay), 2) AS gross_payroll,
    ROUND(
        SUM(federal_tax + provincial_tax),
        2
    ) AS total_income_tax,
    ROUND(SUM(cpp + ei), 2)
        AS employee_cpp_ei_contributions,
    ROUND(SUM(other_deductions), 2)
        AS other_deductions,
    ROUND(
        SUM(
            federal_tax + provincial_tax
            + cpp + ei + other_deductions
        ),
        2
    ) AS total_recorded_deductions,
    ROUND(
        100.0 * SUM(
            federal_tax + provincial_tax
            + cpp + ei + other_deductions
        ) / NULLIF(SUM(gross_pay), 0),
        2
    ) AS effective_deduction_rate_percentage,
    ROUND(
        100.0 * SUM(net_pay)
        / NULLIF(SUM(gross_pay), 0),
        2
    ) AS net_to_gross_percentage
FROM gusto_payroll_bc
GROUP BY role
ORDER BY effective_deduction_rate_percentage DESC;


-- ============================================================
-- QUERY 59: Payroll-to-Bank Reconciliation
-- Compare monthly Gusto payments against secondary checking
-- payroll debits
-- ============================================================

WITH payroll_monthly AS (
    SELECT
        DATE_TRUNC('month', pay_date)::DATE AS payroll_month,
        COUNT(*) AS payroll_payment_records,
        COUNT(DISTINCT pay_date) AS payroll_dates,
        SUM(amount) AS recorded_payroll_amount
    FROM gusto_payroll
    GROUP BY 1
),
bank_monthly AS (
    SELECT
        DATE_TRUNC('month', date)::DATE AS payroll_month,
        COUNT(*) AS bank_payroll_transactions,
        SUM(amount) AS bank_payroll_amount
    FROM checking_account_secondary
    WHERE LOWER(TRIM(category)) = 'payroll'
      AND LOWER(TRIM(type)) = 'debit'
    GROUP BY 1
)
SELECT
    COALESCE(p.payroll_month, b.payroll_month)
        AS payroll_month,
    COALESCE(p.payroll_payment_records, 0)
        AS payroll_payment_records,
    COALESCE(p.payroll_dates, 0)
        AS payroll_dates,
    COALESCE(b.bank_payroll_transactions, 0)
        AS bank_payroll_transactions,
    COALESCE(p.recorded_payroll_amount, 0)
        AS recorded_payroll_amount,
    COALESCE(b.bank_payroll_amount, 0)
        AS bank_payroll_amount,
    COALESCE(p.recorded_payroll_amount, 0)
        - COALESCE(b.bank_payroll_amount, 0)
        AS payroll_difference,
    ROUND(
        100.0 * b.bank_payroll_amount
        / NULLIF(p.recorded_payroll_amount, 0),
        2
    ) AS bank_to_payroll_amount_percentage,
    CASE
        WHEN p.payroll_month IS NULL
            THEN 'Missing Payroll Records'
        WHEN b.payroll_month IS NULL
            THEN 'Missing Bank Payroll Records'
        WHEN ABS(
            p.recorded_payroll_amount - b.bank_payroll_amount
        ) <= 0.01
            THEN 'Monthly Amount Match'
        ELSE 'Amount Difference - Review Required'
    END AS reconciliation_status
FROM payroll_monthly p
FULL OUTER JOIN bank_monthly b
    ON p.payroll_month = b.payroll_month
ORDER BY payroll_month;


-- ============================================================
-- QUERY 60: Payroll Financial Control Scorecard
-- ============================================================

WITH bc_calculation AS (
    SELECT
        *,
        gross_pay - (
            federal_tax + provincial_tax
            + cpp + ei + other_deductions
        ) AS expected_net_base
    FROM gusto_payroll_bc
),
bc_validation AS (
    SELECT
        *,
        LEAST(
            ABS(ROUND(expected_net_base, 2) - net_pay),
            ABS(ROUND(expected_net_base + tips, 2) - net_pay),
            ABS(
                ROUND(
                    expected_net_base + travel_reimbursement,
                    2
                ) - net_pay
            ),
            ABS(
                ROUND(
                    expected_net_base + tips
                    + travel_reimbursement,
                    2
                ) - net_pay
            )
        ) AS minimum_difference
    FROM bc_calculation
),
gusto_duplicate_groups AS (
    SELECT employee_id, pay_date
    FROM gusto_payroll
    GROUP BY employee_id, pay_date
    HAVING COUNT(*) > 1
),
bc_duplicate_groups AS (
    SELECT employee_id, pay_date
    FROM gusto_payroll_bc
    GROUP BY employee_id, pay_date
    HAVING COUNT(*) > 1
),
payroll_monthly AS (
    SELECT
        DATE_TRUNC('month', pay_date)::DATE AS payroll_month,
        SUM(amount) AS payroll_amount
    FROM gusto_payroll
    GROUP BY 1
),
bank_monthly AS (
    SELECT
        DATE_TRUNC('month', date)::DATE AS payroll_month,
        SUM(amount) AS bank_amount
    FROM checking_account_secondary
    WHERE LOWER(TRIM(category)) = 'payroll'
      AND LOWER(TRIM(type)) = 'debit'
    GROUP BY 1
),
monthly_reconciliation AS (
    SELECT
        p.payroll_amount,
        b.bank_amount
    FROM payroll_monthly p
    FULL OUTER JOIN bank_monthly b
        ON p.payroll_month = b.payroll_month
),
controls AS (
    SELECT
        'Gusto Positive Payment Validation' AS control_name,
        COUNT(*) AS total_checks,
        COUNT(*) FILTER (
            WHERE amount > 0
        ) AS passed_checks
    FROM gusto_payroll

    UNION ALL

    SELECT
        'Gusto Employee-Date Uniqueness',
        COUNT(*),
        COUNT(*) FILTER (
            WHERE NOT EXISTS (
                SELECT 1
                FROM gusto_duplicate_groups d
                WHERE d.employee_id = g.employee_id
                  AND d.pay_date = g.pay_date
            )
        )
    FROM gusto_payroll g

    UNION ALL

    SELECT
        'BC Employee-Date Uniqueness',
        COUNT(*),
        COUNT(*) FILTER (
            WHERE NOT EXISTS (
                SELECT 1
                FROM bc_duplicate_groups d
                WHERE d.employee_id = b.employee_id
                  AND d.pay_date = b.pay_date
            )
        )
    FROM gusto_payroll_bc b

    UNION ALL

    SELECT
        'BC Positive Gross Pay Validation',
        COUNT(*),
        COUNT(*) FILTER (
            WHERE gross_pay > 0
        )
    FROM gusto_payroll_bc

    UNION ALL

    SELECT
        'BC Nonnegative Net Pay Validation',
        COUNT(*),
        COUNT(*) FILTER (
            WHERE net_pay >= 0
        )
    FROM gusto_payroll_bc

    UNION ALL

    SELECT
        'BC Nonnegative Deduction Validation',
        COUNT(*),
        COUNT(*) FILTER (
            WHERE federal_tax >= 0
              AND provincial_tax >= 0
              AND cpp >= 0
              AND ei >= 0
              AND other_deductions >= 0
        )
    FROM gusto_payroll_bc

    UNION ALL

    SELECT
        'BC Nonnegative Employer Contributions',
        COUNT(*),
        COUNT(*) FILTER (
            WHERE employer_cpp >= 0
              AND employer_ei >= 0
        )
    FROM gusto_payroll_bc

    UNION ALL

    SELECT
        'BC Gross-to-Net Formula Candidate Match',
        COUNT(*),
        COUNT(*) FILTER (
            WHERE minimum_difference <= 0.01
        )
    FROM bc_validation

    UNION ALL

    SELECT
        'Gusto Monthly Bank Amount Matching',
        COUNT(*),
        COUNT(*) FILTER (
            WHERE payroll_amount IS NOT NULL
              AND bank_amount IS NOT NULL
              AND ABS(payroll_amount - bank_amount) <= 0.01
        )
    FROM monthly_reconciliation
)
SELECT
    control_name,
    total_checks,
    passed_checks,
    total_checks - passed_checks AS failed_checks,
    ROUND(
        100.0 * passed_checks
        / NULLIF(total_checks, 0),
        2
    ) AS pass_percentage,
    CASE
        WHEN total_checks = 0 THEN 'No Records'
        WHEN total_checks = passed_checks THEN 'Passed'
        ELSE 'Review Required'
    END AS control_status
FROM controls
ORDER BY pass_percentage DESC, control_name;


-- ============================================================
-- END OF DAY 4
-- ============================================================
