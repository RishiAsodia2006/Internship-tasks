-- 04_fact.sql
-- Build analytics.fact_loan from staging.loans_clean and the five dimensions.
-- Run after 03_dimensions.sql. Safe to rerun: ON CONFLICT (loan_key) DO NOTHING.
-- Missing dates map to dim_date key 0 (Unknown). Missing measures stay NULL.
-- Text is normalised once in src; dimension joins then use plain column equality.

SET enable_nestloop = off;

WITH src AS MATERIALIZED (
    SELECT
        s.loan_key,
        s.approvaldate,
        s.firstdisbursementdate,
        s.paidinfulldate,
        s.chargeoffdate,
        s.asofdate,
        s.grossapproval,
        s.sbaguaranteedapproval,
        s.initialinterestrate,
        s.terminmonths,
        s.grosschargeoffamount,
        s.jobssupported,
        s.loanstatus,
        s.source_file,
        COALESCE(NULLIF(TRIM(E' \t\r\n' || CHR(160) FROM s.collateralind), ''), 'Unknown') AS collateral_ind,
        COALESCE(NULLIF(TRIM(E' \t\r\n' || CHR(160) FROM s.soldsecmrktind), ''), 'Unknown') AS sold_sec_mrkt_ind,
        COALESCE(NULLIF(TRIM(E' \t\r\n' || CHR(160) FROM s.businesstype), ''), 'Unknown') AS business_type,
        COALESCE(NULLIF(TRIM(E' \t\r\n' || CHR(160) FROM s.businessage), ''), 'Unknown') AS business_age,
        COALESCE(NULLIF(TRIM(E' \t\r\n' || CHR(160) FROM s.naicscode), ''), 'Unknown') AS naics_code,
        COALESCE(NULLIF(TRIM(E' \t\r\n' || CHR(160) FROM s.naicsdescription), ''), 'Unknown') AS naics_description,
        COALESCE(NULLIF(TRIM(E' \t\r\n' || CHR(160) FROM s.franchisecode), ''), 'Unknown') AS franchise_code,
        COALESCE(NULLIF(TRIM(E' \t\r\n' || CHR(160) FROM s.franchisename), ''), 'Unknown') AS franchise_name,
        COALESCE(NULLIF(TRIM(E' \t\r\n' || CHR(160) FROM s.projectstate), ''), 'Unknown') AS project_state,
        COALESCE(NULLIF(TRIM(E' \t\r\n' || CHR(160) FROM s.projectcounty), ''), 'Unknown') AS project_county,
        COALESCE(NULLIF(TRIM(E' \t\r\n' || CHR(160) FROM s.congressionaldistrict), ''), 'Unknown') AS congressional_district,
        COALESCE(NULLIF(TRIM(E' \t\r\n' || CHR(160) FROM s.sbadistrictoffice), ''), 'Unknown') AS sba_district_office,
        COALESCE(NULLIF(TRIM(E' \t\r\n' || CHR(160) FROM s.locationid), ''), 'UNKNOWN') AS location_id,
        COALESCE(NULLIF(TRIM(E' \t\r\n' || CHR(160) FROM s.program), ''), 'Unknown') AS program,
        COALESCE(NULLIF(TRIM(E' \t\r\n' || CHR(160) FROM s.processingmethod), ''), 'Unknown') AS processing_method,
        COALESCE(NULLIF(TRIM(E' \t\r\n' || CHR(160) FROM s.fixedorvariableinterestind), ''), 'Unknown') AS fixed_or_variable_ind,
        COALESCE(NULLIF(TRIM(E' \t\r\n' || CHR(160) FROM s.revolverstatus), ''), 'Unknown') AS revolver_raw
    FROM staging.loans_clean s
)
INSERT INTO analytics.fact_loan (
    loan_key,
    approval_date_key,
    first_disbursement_date_key,
    paid_in_full_date_key,
    charge_off_date_key,
    as_of_date_key,
    business_key,
    location_key,
    lender_key,
    program_key,
    gross_approval,
    sba_guaranteed_approval,
    initial_interest_rate,
    term_months,
    gross_charge_off_amount,
    jobs_supported,
    loan_status,
    collateral_ind,
    sold_sec_mrkt_ind,
    source_file
)
SELECT
    s.loan_key,
    COALESCE(TO_CHAR(s.approvaldate, 'YYYYMMDD')::integer, 0),
    COALESCE(TO_CHAR(s.firstdisbursementdate, 'YYYYMMDD')::integer, 0),
    COALESCE(TO_CHAR(s.paidinfulldate, 'YYYYMMDD')::integer, 0),
    COALESCE(TO_CHAR(s.chargeoffdate, 'YYYYMMDD')::integer, 0),
    COALESCE(TO_CHAR(s.asofdate, 'YYYYMMDD')::integer, 0),
    b.business_key,
    loc.location_key,
    ln.lender_key,
    p.program_key,
    s.grossapproval,
    s.sbaguaranteedapproval,
    s.initialinterestrate,
    s.terminmonths,
    s.grosschargeoffamount,
    s.jobssupported,
    s.loanstatus,
    s.collateral_ind,
    s.sold_sec_mrkt_ind,
    s.source_file
FROM src s
JOIN analytics.dim_business b
  ON b.business_type     = s.business_type
 AND b.business_age      = s.business_age
 AND b.naics_code        = s.naics_code
 AND b.naics_description = s.naics_description
 AND b.franchise_code    = s.franchise_code
 AND b.franchise_name    = s.franchise_name
JOIN analytics.dim_location loc
  ON loc.project_state          = s.project_state
 AND loc.project_county         = s.project_county
 AND loc.congressional_district = s.congressional_district
 AND loc.sba_district_office    = s.sba_district_office
JOIN analytics.dim_lender ln
  ON ln.location_id = s.location_id
JOIN analytics.dim_program p
  ON p.program               = s.program
 AND p.processing_method     = s.processing_method
 AND p.fixed_or_variable_ind = s.fixed_or_variable_ind
 AND p.revolver_raw          = s.revolver_raw
ON CONFLICT (loan_key) DO NOTHING;

SELECT COUNT(*) AS fact_rows FROM analytics.fact_loan;
