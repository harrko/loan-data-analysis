-- Question: is the loans table complete and clean enough to use?
-- Expected: 2,925,492 loans, all ids unique, June 2007 to September 2020, no payment mismatches.

SELECT
    count(*)                                       AS loans,
    count(DISTINCT id)                             AS unique_ids,
    min(issue_date)                                AS first_issue,
    max(issue_date)                                AS last_issue,
    count(*) FILTER (WHERE int_rate_pct IS NULL)   AS missing_rate,
    count(*) FILTER (
        WHERE abs(total_paid - (principal_paid + interest_paid + late_fees_paid + recoveries)) > 1
    )                                              AS payment_mismatches
FROM loans;

SELECT
    loan_status,
    count(*)                                              AS loans,
    round(100.0 * count(*) / sum(count(*)) OVER (), 2)    AS share_pct
FROM loans
GROUP BY loan_status
ORDER BY loans DESC;
