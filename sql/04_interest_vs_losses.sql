-- Question: did the interest cover the losses in each grade?
-- Scope: finished loans issued through 2015. Loans in default count as a loss.
--
-- net_return            = interest and late fees - net loss after recoveries
-- avg_rate_pct          = average interest rate per year
-- the other percentages = share of the amount funded, over the whole life of the loans
--
-- Not included: LendingClub's fees and the cost of funding the loans.

WITH grade_totals AS (
    SELECT
        grade,
        SUM(funded_amount) AS funded,
        AVG(int_rate_pct) AS avg_rate_pct,
        SUM(interest_paid) AS interest_paid,
        SUM(late_fees_paid) AS late_fees_paid,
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
    ((interest_paid + late_fees_paid) - (unpaid_principal - recoveries + collection_fee))::BIGINT AS net_return,
    ROUND(avg_rate_pct, 1) AS avg_rate_pct,
    ROUND(100.0 * (interest_paid + late_fees_paid) / funded, 1) AS interest_and_fees_pct,
    ROUND(100.0 * (unpaid_principal - recoveries + collection_fee) / funded, 1) AS net_loss_pct,
    ROUND(100.0 * net_return / funded, 1) AS net_return_pct
FROM grade_totals
ORDER BY grade;
