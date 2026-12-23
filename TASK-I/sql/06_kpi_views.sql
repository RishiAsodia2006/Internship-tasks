-- 06_kpi_views.sql
-- Analytics views that follow documentation/kpi_definitions.md.
-- Run after 04_fact.sql. Use CREATE OR REPLACE VIEW so reruns are safe.
-- Rates are percentages. Count-based and amount-based charge-off rates stay separate.

-- Base view for resolved outcomes: PIF = 0, CHGOFF = 1.
CREATE OR REPLACE VIEW analytics.v_loans_resolved AS
SELECT
    f.loan_key,
    f.loan_status,
    CASE WHEN f.loan_status = 'CHGOFF' THEN 1 ELSE 0 END AS is_chargeoff,
    d.sba_fiscal_year AS approval_fy,
    d.full_date AS approval_date,
    f.gross_approval,
    f.sba_guaranteed_approval,
    f.gross_charge_off_amount,
    f.term_months,
    f.initial_interest_rate,
    f.business_key,
    f.location_key,
    f.lender_key,
    f.program_key
FROM analytics.fact_loan f
JOIN analytics.dim_date d ON d.date_key = f.approval_date_key
WHERE f.loan_status IN ('PIF', 'CHGOFF');

-- Overall KPI row.
CREATE OR REPLACE VIEW analytics.v_kpi_summary AS
SELECT
    COUNT(*) AS total_loans,
    SUM(gross_approval) AS total_approved_amount,
    ROUND(AVG(gross_approval), 2) AS average_loan_amount,
    COUNT(*) FILTER (WHERE loan_status = 'PIF') AS total_pif,
    COUNT(*) FILTER (WHERE loan_status = 'CHGOFF') AS total_chgoff,
    COUNT(*) FILTER (WHERE loan_status IN ('PIF', 'CHGOFF')) AS resolved_loans,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE loan_status = 'CHGOFF')
        / NULLIF(COUNT(*) FILTER (WHERE loan_status IN ('PIF', 'CHGOFF')), 0),
        2
    ) AS charge_off_rate_count_pct,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE loan_status = 'PIF')
        / NULLIF(COUNT(*) FILTER (WHERE loan_status IN ('PIF', 'CHGOFF')), 0),
        2
    ) AS pif_rate_count_pct,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE loan_status IN ('PIF', 'CHGOFF'))
        / NULLIF(COUNT(*), 0),
        2
    ) AS resolved_share_pct,
    SUM(gross_charge_off_amount) FILTER (WHERE loan_status = 'CHGOFF') AS total_charge_off_amount,
    ROUND(
        100.0 * SUM(gross_charge_off_amount) FILTER (WHERE loan_status = 'CHGOFF')
        / NULLIF(SUM(gross_approval) FILTER (WHERE loan_status IN ('PIF', 'CHGOFF')), 0),
        2
    ) AS charge_off_rate_amount_pct,
    ROUND(AVG(term_months), 2) AS average_loan_term,
    SUM(jobs_supported) AS jobs_supported,
    ROUND(100.0 * SUM(sba_guaranteed_approval) / NULLIF(SUM(gross_approval), 0), 2) AS guaranteed_share_pct
FROM analytics.fact_loan;

-- BQ01: lending volume and charge-off rate by SBA fiscal year derived from ApprovalDate.
CREATE OR REPLACE VIEW analytics.v_kpi_by_fy AS
SELECT
    d.sba_fiscal_year AS approval_fy,
    COUNT(*) AS total_loans,
    SUM(f.gross_approval) AS total_approved_amount,
    COUNT(*) FILTER (WHERE f.loan_status = 'PIF') AS total_pif,
    COUNT(*) FILTER (WHERE f.loan_status = 'CHGOFF') AS total_chgoff,
    COUNT(*) FILTER (WHERE f.loan_status IN ('PIF', 'CHGOFF')) AS resolved_loans,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE f.loan_status = 'CHGOFF')
        / NULLIF(COUNT(*) FILTER (WHERE f.loan_status IN ('PIF', 'CHGOFF')), 0),
        2
    ) AS charge_off_rate_count_pct,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE f.loan_status IN ('PIF', 'CHGOFF'))
        / NULLIF(COUNT(*), 0),
        2
    ) AS resolved_share_pct
FROM analytics.fact_loan f
JOIN analytics.dim_date d ON d.date_key = f.approval_date_key
GROUP BY d.sba_fiscal_year;

-- BQ02: industry mix by 2-digit NAICS, full NAICS code and description.
CREATE OR REPLACE VIEW analytics.v_kpi_by_industry AS
SELECT
    LEFT(b.naics_code, 2) AS naics_2digit,
    b.naics_code,
    b.naics_description,
    COUNT(*) AS total_loans,
    SUM(f.gross_approval) AS total_approved_amount,
    ROUND(
        100.0 * SUM(f.gross_approval)
        / NULLIF(SUM(SUM(f.gross_approval)) OVER (), 0),
        2
    ) AS approved_amount_share_pct,
    COUNT(*) FILTER (WHERE f.loan_status IN ('PIF', 'CHGOFF')) AS resolved_loans,
    COUNT(*) FILTER (WHERE f.loan_status = 'CHGOFF') AS total_chgoff,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE f.loan_status = 'CHGOFF')
        / NULLIF(COUNT(*) FILTER (WHERE f.loan_status IN ('PIF', 'CHGOFF')), 0),
        2
    ) AS charge_off_rate_count_pct
FROM analytics.fact_loan f
JOIN analytics.dim_business b ON b.business_key = f.business_key
GROUP BY LEFT(b.naics_code, 2), b.naics_code, b.naics_description;

-- BQ03: project state activity and charge-off rate.
CREATE OR REPLACE VIEW analytics.v_kpi_by_state AS
SELECT
    l.project_state,
    COUNT(*) AS total_loans,
    SUM(f.gross_approval) AS total_approved_amount,
    ROUND(
        100.0 * SUM(f.gross_approval)
        / NULLIF(SUM(SUM(f.gross_approval)) OVER (), 0),
        2
    ) AS approved_amount_share_pct,
    COUNT(*) FILTER (WHERE f.loan_status IN ('PIF', 'CHGOFF')) AS resolved_loans,
    COUNT(*) FILTER (WHERE f.loan_status = 'CHGOFF') AS total_chgoff,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE f.loan_status = 'CHGOFF')
        / NULLIF(COUNT(*) FILTER (WHERE f.loan_status IN ('PIF', 'CHGOFF')), 0),
        2
    ) AS charge_off_rate_count_pct
FROM analytics.fact_loan f
JOIN analytics.dim_location l ON l.location_key = f.location_key
GROUP BY l.project_state;

-- BQ05 and BQ06 support: segments used in diagnostics and the term hypothesis test.
CREATE OR REPLACE VIEW analytics.v_kpi_by_business_age AS
SELECT
    b.business_age,
    COUNT(*) AS total_loans,
    COUNT(*) FILTER (WHERE f.loan_status IN ('PIF', 'CHGOFF')) AS resolved_loans,
    COUNT(*) FILTER (WHERE f.loan_status = 'CHGOFF') AS total_chgoff,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE f.loan_status = 'CHGOFF')
        / NULLIF(COUNT(*) FILTER (WHERE f.loan_status IN ('PIF', 'CHGOFF')), 0),
        2
    ) AS charge_off_rate_count_pct
FROM analytics.fact_loan f
JOIN analytics.dim_business b ON b.business_key = f.business_key
GROUP BY b.business_age;

CREATE OR REPLACE VIEW analytics.v_kpi_by_business_type AS
SELECT
    b.business_type,
    COUNT(*) AS total_loans,
    COUNT(*) FILTER (WHERE f.loan_status IN ('PIF', 'CHGOFF')) AS resolved_loans,
    COUNT(*) FILTER (WHERE f.loan_status = 'CHGOFF') AS total_chgoff,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE f.loan_status = 'CHGOFF')
        / NULLIF(COUNT(*) FILTER (WHERE f.loan_status IN ('PIF', 'CHGOFF')), 0),
        2
    ) AS charge_off_rate_count_pct
FROM analytics.fact_loan f
JOIN analytics.dim_business b ON b.business_key = f.business_key
GROUP BY b.business_type;

CREATE OR REPLACE VIEW analytics.v_kpi_by_term_band AS
SELECT
    CASE
        WHEN f.term_months IS NULL THEN 'Unknown'
        WHEN f.term_months < 36 THEN 'Under 36 months'
        WHEN f.term_months < 60 THEN '36-59 months'
        WHEN f.term_months < 120 THEN '60-119 months'
        ELSE '120 months or more'
    END AS term_band,
    COUNT(*) AS total_loans,
    COUNT(*) FILTER (WHERE f.loan_status IN ('PIF', 'CHGOFF')) AS resolved_loans,
    COUNT(*) FILTER (WHERE f.loan_status = 'CHGOFF') AS total_chgoff,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE f.loan_status = 'CHGOFF')
        / NULLIF(COUNT(*) FILTER (WHERE f.loan_status IN ('PIF', 'CHGOFF')), 0),
        2
    ) AS charge_off_rate_count_pct,
    ROUND(AVG(f.term_months), 1) AS avg_term_months
FROM analytics.fact_loan f
GROUP BY 1;

SELECT * FROM analytics.v_kpi_summary;
