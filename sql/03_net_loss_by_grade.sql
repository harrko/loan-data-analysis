-- Question: how much money was lost after recoveries, by grade?
-- Scope: finished loans issued through 2015. Loans in default count as a loss.
--
-- net_loss     = unpaid principal - recoveries + collection fees
-- net_loss_pct = share of the amount funded
-- recovery_pct = share of the unpaid principal, before collection fees

WITH grade_totals AS (
    SELECT
        grade,
        SUM(funded_amount) AS funded,
        SUM(CASE loan_status
                WHEN 'Charged Off' THEN funded_amount - principal_paid
                WHEN 'Does not meet the credit policy. Status:Charged Off' THEN funded_amount - principal_paid
                WHEN 'Default' THEN funded_amount - principal_paid
                ELSE 0
            END) AS unpaid_principal,
        SUM(recoveries) AS recoveries,
        SUM(collection_fee) AS collection_fee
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
    funded::BIGINT AS funded,
    (unpaid_principal - recoveries + collection_fee)::BIGINT AS net_loss,
    ROUND(100.0 * net_loss / funded, 1) AS net_loss_pct,
    ROUND(100.0 * recoveries / unpaid_principal, 1) AS recovery_pct
FROM grade_totals
ORDER BY grade;
