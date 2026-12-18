-- Question: if LendingClub had raised its minimum FICO score above 660, how much lending
-- would it have given up, and how much better would the loans it kept have performed?
-- Scope: finished loans issued through 2015. Loans in default count as a loss.
-- Scores below 660 are left out: almost all of those loans were outside the normal credit policy.
-- FICO = fico_range_low, the score when the borrower applied.
--
-- fico_band            = 20-point band by its lowest score (660-679); the top band is 780 and above
-- loans                = finished loans in the band
-- chargeoff_pct        = share of the band's loans that were charged off
-- net_return_pct       = (everything paid back - amount funded - collection fees) / amount funded,
--                        the same as query 04's net return
--
-- If the minimum score had been the band's lowest score (this band and every band above it):
-- kept_loans_pct       = share of all loans that would still have been made
-- kept_chargeoff_pct   = charge-off rate of those loans
-- kept_net_return_pct  = net return of those loans, as a share of the amount funded
-- kept_net_return      = net return of those loans, in dollars
--
-- Limit: the data has approved loans only, so it shows what raising the minimum would do,
-- not what lowering it would do.

WITH band_totals AS (
    SELECT
        CASE
            WHEN fico_range_low BETWEEN 660 AND 679 THEN '660-679'
            WHEN fico_range_low BETWEEN 680 AND 699 THEN '680-699'
            WHEN fico_range_low BETWEEN 700 AND 719 THEN '700-719'
            WHEN fico_range_low BETWEEN 720 AND 739 THEN '720-739'
            WHEN fico_range_low BETWEEN 740 AND 759 THEN '740-759'
            WHEN fico_range_low BETWEEN 760 AND 779 THEN '760-779'
            ELSE '780+'
        END AS fico_band,
        COUNT(*) AS loans,
        SUM(CASE loan_status
                WHEN 'Charged Off' THEN 1
                WHEN 'Does not meet the credit policy. Status:Charged Off' THEN 1
                WHEN 'Default' THEN 1
                ELSE 0
            END) AS chargeoff,
        SUM(funded_amount) AS funded,
        SUM(total_paid - funded_amount - collection_fee) AS net_return
    FROM loans
    WHERE issue_date < '2016-01-01'
      AND loan_status IN (
          'Fully Paid',
          'Charged Off',
          'Does not meet the credit policy. Status:Fully Paid',
          'Does not meet the credit policy. Status:Charged Off',
          'Default'
      )
      AND fico_range_low >= 660
    GROUP BY fico_band
)
SELECT
    fico_band,
    loans,
    ROUND(100.0 * chargeoff / loans, 1) AS chargeoff_pct,
    ROUND(100.0 * net_return / funded, 1) AS net_return_pct,
    ROUND(100.0 * SUM(loans) OVER kept / SUM(loans) OVER (), 1) AS kept_loans_pct,
    ROUND(100.0 * SUM(chargeoff) OVER kept / SUM(loans) OVER kept, 1) AS kept_chargeoff_pct,
    ROUND(100.0 * SUM(net_return) OVER kept / SUM(funded) OVER kept, 1) AS kept_net_return_pct,
    (SUM(net_return) OVER kept)::BIGINT AS kept_net_return
FROM band_totals
-- "kept" = this band and every band above it (the labels sort correctly as text)
WINDOW kept AS (ORDER BY fico_band ROWS BETWEEN CURRENT ROW AND UNBOUNDED FOLLOWING)
ORDER BY fico_band;
