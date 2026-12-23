-- 03_dimensions.sql
-- Build analytics dimensions from staging.loans_clean.
-- Run after 01_schema.sql and 02_load.sql.
-- Safe to rerun: ON CONFLICT DO NOTHING.

-- Dim_Date: one row per calendar date across all five source date fields.
-- Key 0 (Unknown) is seeded by 01_schema.sql and kept by ON CONFLICT DO NOTHING.
WITH bounds AS (
    SELECT MIN(d) AS min_date, MAX(d) AS max_date
    FROM (
        SELECT approvaldate AS d FROM staging.loans_clean WHERE approvaldate IS NOT NULL
        UNION ALL SELECT firstdisbursementdate FROM staging.loans_clean WHERE firstdisbursementdate IS NOT NULL
        UNION ALL SELECT paidinfulldate FROM staging.loans_clean WHERE paidinfulldate IS NOT NULL
        UNION ALL SELECT chargeoffdate FROM staging.loans_clean WHERE chargeoffdate IS NOT NULL
        UNION ALL SELECT asofdate FROM staging.loans_clean WHERE asofdate IS NOT NULL
    ) all_dates
),
spine AS (
    SELECT generate_series(min_date, max_date, INTERVAL '1 day')::date AS full_date
    FROM bounds
)
INSERT INTO analytics.dim_date (
    date_key, full_date, day, month, quarter, year, sba_fiscal_year, is_unknown
)
SELECT
    TO_CHAR(full_date, 'YYYYMMDD')::integer AS date_key,
    full_date,
    EXTRACT(DAY FROM full_date)::integer AS day,
    EXTRACT(MONTH FROM full_date)::integer AS month,
    EXTRACT(QUARTER FROM full_date)::integer AS quarter,
    EXTRACT(YEAR FROM full_date)::integer AS year,
    CASE
        WHEN EXTRACT(MONTH FROM full_date) >= 10 THEN EXTRACT(YEAR FROM full_date)::integer + 1
        ELSE EXTRACT(YEAR FROM full_date)::integer
    END AS sba_fiscal_year,
    FALSE AS is_unknown
FROM spine
ON CONFLICT (date_key) DO NOTHING;

-- Dim_Business: trim text before matching so whitespace variants collapse.
-- Expected 46,714 rows.
INSERT INTO analytics.dim_business (
    business_type, business_age, naics_code, naics_description,
    franchise_code, franchise_name
)
SELECT DISTINCT
    COALESCE(NULLIF(TRIM(E' \t\r\n' || CHR(160) FROM businesstype), ''), 'Unknown'),
    COALESCE(NULLIF(TRIM(E' \t\r\n' || CHR(160) FROM businessage), ''), 'Unknown'),
    COALESCE(NULLIF(TRIM(E' \t\r\n' || CHR(160) FROM naicscode), ''), 'Unknown'),
    COALESCE(NULLIF(TRIM(E' \t\r\n' || CHR(160) FROM naicsdescription), ''), 'Unknown'),
    COALESCE(NULLIF(TRIM(E' \t\r\n' || CHR(160) FROM franchisecode), ''), 'Unknown'),
    COALESCE(NULLIF(TRIM(E' \t\r\n' || CHR(160) FROM franchisename), ''), 'Unknown')
FROM staging.loans_clean
ON CONFLICT (
    business_type, business_age, naics_code, naics_description,
    franchise_code, franchise_name
) DO NOTHING;

-- Dim_Location: project location only. LocationID is a lender identifier, not geography.
-- Expected 5,655 rows.
INSERT INTO analytics.dim_location (
    project_state, project_county, congressional_district, sba_district_office
)
SELECT DISTINCT
    COALESCE(NULLIF(TRIM(E' \t\r\n' || CHR(160) FROM projectstate), ''), 'Unknown'),
    COALESCE(NULLIF(TRIM(E' \t\r\n' || CHR(160) FROM projectcounty), ''), 'Unknown'),
    COALESCE(NULLIF(TRIM(E' \t\r\n' || CHR(160) FROM congressionaldistrict), ''), 'Unknown'),
    COALESCE(NULLIF(TRIM(E' \t\r\n' || CHR(160) FROM sbadistrictoffice), ''), 'Unknown')
FROM staging.loans_clean
ON CONFLICT (
    project_state, project_county, congressional_district, sba_district_office
) DO NOTHING;

-- Dim_Lender: LocationID is SBA's unique lender ID code.
-- One row per LocationID plus one UNKNOWN row for the 1 missing value. Expected 3,439 rows.
INSERT INTO analytics.dim_lender (
    location_id, bank_name, bank_fdic_number, bank_ncua_number,
    bank_city, bank_state, bank_zip
)
SELECT DISTINCT
    COALESCE(NULLIF(TRIM(E' \t\r\n' || CHR(160) FROM locationid), ''), 'UNKNOWN'),
    COALESCE(NULLIF(TRIM(E' \t\r\n' || CHR(160) FROM bankname), ''), 'Unknown'),
    COALESCE(NULLIF(TRIM(E' \t\r\n' || CHR(160) FROM bankfdicnumber), ''), 'Unknown'),
    COALESCE(NULLIF(TRIM(E' \t\r\n' || CHR(160) FROM bankncuanumber), ''), 'Unknown'),
    COALESCE(NULLIF(TRIM(E' \t\r\n' || CHR(160) FROM bankcity), ''), 'Unknown'),
    COALESCE(NULLIF(TRIM(E' \t\r\n' || CHR(160) FROM bankstate), ''), 'Unknown'),
    COALESCE(NULLIF(TRIM(E' \t\r\n' || CHR(160) FROM bankzip), ''), 'Unknown')
FROM staging.loans_clean
ON CONFLICT (location_id) DO NOTHING;

-- Dim_Program: program, processing method, interest type and revolver status.
-- Dictionary says RevolverStatus 0=Term, 1=Revolver; cleaned data uses Y/N.
-- Expected 91 rows.
INSERT INTO analytics.dim_program (
    program, processing_method, fixed_or_variable_ind,
    interest_type, revolver_raw, revolver_status
)
SELECT DISTINCT
    COALESCE(NULLIF(TRIM(E' \t\r\n' || CHR(160) FROM program), ''), 'Unknown'),
    COALESCE(NULLIF(TRIM(E' \t\r\n' || CHR(160) FROM processingmethod), ''), 'Unknown'),
    COALESCE(NULLIF(TRIM(E' \t\r\n' || CHR(160) FROM fixedorvariableinterestind), ''), 'Unknown'),
    CASE COALESCE(NULLIF(TRIM(E' \t\r\n' || CHR(160) FROM fixedorvariableinterestind), ''), 'Unknown')
        WHEN 'F' THEN 'Fixed'
        WHEN 'V' THEN 'Variable'
        ELSE 'Unknown'
    END,
    COALESCE(NULLIF(TRIM(E' \t\r\n' || CHR(160) FROM revolverstatus), ''), 'Unknown'),
    CASE COALESCE(NULLIF(TRIM(E' \t\r\n' || CHR(160) FROM revolverstatus), ''), 'Unknown')
        WHEN 'Y' THEN 'Revolver'
        WHEN 'N' THEN 'Term'
        ELSE 'Unknown'
    END
FROM staging.loans_clean
ON CONFLICT (program, processing_method, fixed_or_variable_ind, revolver_raw) DO NOTHING;

SELECT
    (SELECT COUNT(*) FROM analytics.dim_date)      AS dim_date_rows,
    (SELECT COUNT(*) FROM analytics.dim_business)  AS dim_business_rows,
    (SELECT COUNT(*) FROM analytics.dim_location)  AS dim_location_rows,
    (SELECT COUNT(*) FROM analytics.dim_lender)    AS dim_lender_rows,
    (SELECT COUNT(*) FROM analytics.dim_program)   AS dim_program_rows;
