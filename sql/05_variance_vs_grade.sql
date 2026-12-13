-- Question: which loan purposes did worse than their grades predict? (variance analysis)
-- Scope: finished loans issued through 2015; purposes with at least 1,000 loans.
-- Loans in default count as a loss.
--
-- expected_pct = charge-off rate of each loan's own grade, averaged by purpose (the "budget")
-- actual_pct   = charge-off rate of the purpose
-- variance_pts = actual - expected; positive means more charge-offs than the grades predict

WITH finished_loans AS (
    SELECT
        purpose,
        grade,
        CASE loan_status
            WHEN 'Charged Off' THEN 1
            WHEN 'Does not meet the credit policy. Status:Charged Off' THEN 1
            WHEN 'Default' THEN 1
            ELSE 0
        END AS charged_off
    FROM loans
    WHERE issue_date < '2016-01-01'
      AND loan_status IN (
          'Fully Paid',
          'Charged Off',
          'Does not meet the credit policy. Status:Fully Paid',
          'Does not meet the credit policy. Status:Charged Off',
          'Default'
      )
),
with_grade_rate AS (
    SELECT
        purpose,
        charged_off,
        AVG(charged_off) OVER (PARTITION BY grade) AS grade_rate
    FROM finished_loans
)
SELECT
    purpose,
    COUNT(*) AS finished_loans,
    ROUND(100.0 * AVG(charged_off), 1) AS actual_pct,
    ROUND(100.0 * AVG(grade_rate), 1) AS expected_pct,
    ROUND(100.0 * (AVG(charged_off) - AVG(grade_rate)), 1) AS variance_pts
FROM with_grade_rate
GROUP BY purpose
HAVING COUNT(*) >= 1000
ORDER BY variance_pts DESC;
