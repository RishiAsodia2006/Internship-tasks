-- 05_quality_checks.sql
-- Run after 04_fact.sql. Expected values come from the cleaned CSV (947,863 rows).
-- First query returns pass/fail flags; later queries show status and known date anomalies.

WITH checks AS (
    SELECT 'staging_rows' AS check_name, 947863::bigint AS expected, COUNT(*)::bigint AS actual
    FROM staging.loans_clean
    UNION ALL
    SELECT 'fact_rows', 947863, COUNT(*) FROM analytics.fact_loan
    UNION ALL
    SELECT 'dim_date_unknown_key', 1, COUNT(*) FROM analytics.dim_date WHERE date_key = 0
    UNION ALL
    SELECT 'dim_business_rows', 46714, COUNT(*) FROM analytics.dim_business
    UNION ALL
    SELECT 'dim_location_rows', 5655, COUNT(*) FROM analytics.dim_location
    UNION ALL
    SELECT 'dim_lender_rows', 3439, COUNT(*) FROM analytics.dim_lender
    UNION ALL
    SELECT 'dim_program_rows', 91, COUNT(*) FROM analytics.dim_program
    UNION ALL
    SELECT 'fact_unknown_approval_date', 0, COUNT(*) FROM analytics.fact_loan WHERE approval_date_key = 0
    UNION ALL
    SELECT 'fact_unknown_disbursement_date', 140362, COUNT(*) FROM analytics.fact_loan WHERE first_disbursement_date_key = 0
    UNION ALL
    SELECT 'fact_unknown_paid_in_full_date', 475876, COUNT(*) FROM analytics.fact_loan WHERE paid_in_full_date_key = 0
    UNION ALL
    SELECT 'fact_unknown_charge_off_date', 905128, COUNT(*) FROM analytics.fact_loan WHERE charge_off_date_key = 0
    UNION ALL
    SELECT 'fact_unknown_as_of_date', 0, COUNT(*) FROM analytics.fact_loan WHERE as_of_date_key = 0
    UNION ALL
    SELECT 'resolved_loans', 514742, COUNT(*) FROM analytics.fact_loan WHERE loan_status IN ('PIF', 'CHGOFF')
    UNION ALL
    SELECT 'status_mismatch_staging_vs_fact', 0, COUNT(*)
    FROM (
        SELECT loan_key, loanstatus AS status FROM staging.loans_clean
        EXCEPT
        SELECT loan_key, loan_status FROM analytics.fact_loan
    ) diff
    UNION ALL
    SELECT 'charge_off_rate_count_pct', 8.31,
           ROUND(
               100.0 * COUNT(*) FILTER (WHERE loan_status = 'CHGOFF')
               / NULLIF(COUNT(*) FILTER (WHERE loan_status IN ('PIF', 'CHGOFF')), 0),
               2
           )::numeric
    FROM analytics.fact_loan
)
SELECT
    check_name,
    expected,
    actual,
    (actual = expected) AS pass
FROM checks
ORDER BY check_name;

SELECT
    loan_status,
    COUNT(*) AS loans,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS share_pct
FROM analytics.fact_loan
GROUP BY loan_status
ORDER BY loans DESC;

-- Known anomalies from cleaning; reported, not fixed.
SELECT
    COUNT(*) FILTER (WHERE firstdisbursementdate < approvaldate) AS disbursement_before_approval,
    COUNT(*) FILTER (WHERE firstdisbursementdate > asofdate) AS disbursement_after_as_of,
    COUNT(*) FILTER (WHERE paidinfulldate < approvaldate) AS paid_in_full_before_approval,
    COUNT(*) FILTER (WHERE paidinfulldate IS NOT NULL AND loanstatus <> 'PIF') AS paid_in_full_on_non_pif,
    COUNT(*) FILTER (WHERE chargeoffdate > asofdate) AS charge_off_after_as_of,
    COUNT(*) FILTER (WHERE loanstatus = 'CHGOFF' AND chargeoffdate IS NULL) AS charge_off_missing_date
FROM staging.loans_clean;
