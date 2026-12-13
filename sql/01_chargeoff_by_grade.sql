-- Question: what share of finished loans was charged off, by grade?
-- Scope: finished loans issued through 2015 (98% of the loans from those years are finished).
-- Loans in default count as a loss.

WITH grade_totals AS (
    SELECT
        grade,
        COUNT(*) AS finished_loans,
        SUM(CASE loan_status
                WHEN 'Charged Off' THEN 1
                WHEN 'Does not meet the credit policy. Status:Charged Off' THEN 1
                WHEN 'Default' THEN 1
                ELSE 0
            END) AS charged_off
    FROM loans
    WHERE issue_date < '2016-01-01'
      AND loan_status IN (
          'Fully Paid',
          'Charged Off',
          'Does not meet the credit policy. Status:Fully Paid',
          'Does not meet the credit policy. Status:Charged Off',
          'Default'
      )
    GROUP BY grade
)
SELECT
    grade,
    finished_loans,
    charged_off::BIGINT AS charged_off,
    ROUND(100.0 * charged_off / finished_loans, 1) AS chargeoff_pct
FROM grade_totals
ORDER BY grade;
