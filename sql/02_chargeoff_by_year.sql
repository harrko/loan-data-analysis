-- Question: how does the charge-off rate change by issue year?
-- Scope: all issue years; the charge-off rate uses finished loans only. Loans in default count as a loss.
--
-- Read with care: from 2017 on, fewer than 71% of the loans are finished. Those that are
-- finished ended early (early repayment or early default), so their rates are not typical of their year.

WITH yearly_totals AS (
    SELECT
        year(issue_date) AS issue_year,
        COUNT(*) AS all_loans,
        SUM(CASE loan_status
                WHEN 'Fully Paid' THEN 1
                WHEN 'Charged Off' THEN 1
                WHEN 'Does not meet the credit policy. Status:Fully Paid' THEN 1
                WHEN 'Does not meet the credit policy. Status:Charged Off' THEN 1
                WHEN 'Default' THEN 1
                ELSE 0
            END) AS finished_loans,
        SUM(CASE loan_status
                WHEN 'Charged Off' THEN 1
                WHEN 'Does not meet the credit policy. Status:Charged Off' THEN 1
                WHEN 'Default' THEN 1
                ELSE 0
            END) AS charged_off
    FROM loans
    GROUP BY issue_year
),
yearly_rates AS (
    SELECT
        issue_year,
        all_loans,
        100.0 * finished_loans / all_loans AS finished_pct,
        100.0 * charged_off / finished_loans AS chargeoff_pct
    FROM yearly_totals
)
SELECT
    issue_year,
    all_loans,
    ROUND(finished_pct, 1) AS finished_pct,
    ROUND(chargeoff_pct, 1) AS chargeoff_pct,
    ROUND(chargeoff_pct - LAG(chargeoff_pct) OVER (ORDER BY issue_year), 1) AS change_vs_prior_year
FROM yearly_rates
ORDER BY issue_year;
