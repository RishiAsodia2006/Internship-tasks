-- TASK-I / Week 3
-- Star schema DDL for PostgreSQL.
-- Source: data/processed/loans_clean.csv (produced by notebook/data_cleaning.ipynb)
-- See documentation/star_schema.md for grain, keys and null rules.

CREATE SCHEMA IF NOT EXISTS raw;
CREATE SCHEMA IF NOT EXISTS staging;
CREATE SCHEMA IF NOT EXISTS analytics;

-- The raw layer is the original CSV files and the Python cleaning notebook.
-- No raw tables are created here because cleaning happens before SQL load.

CREATE TABLE IF NOT EXISTS staging.loans_clean (
    loan_key                 BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    AsOfDate                 DATE,
    Program                  TEXT,
    LocationID               TEXT,
    BorrName                 TEXT,
    BorrStreet               TEXT,
    BorrCity                 TEXT,
    BorrState                TEXT,
    BorrZip                  TEXT,
    BankName                 TEXT,
    BankFDICNumber           TEXT,
    BankNCUANumber           TEXT,
    BankStreet               TEXT,
    BankCity                 TEXT,
    BankState                TEXT,
    BankZip                  TEXT,
    GrossApproval            NUMERIC(18, 2),
    SBAGuaranteedApproval    NUMERIC(18, 2),
    ApprovalDate             DATE,
    ApprovalFY               INTEGER,
    FirstDisbursementDate    DATE,
    ProcessingMethod         TEXT,
    InitialInterestRate      NUMERIC(6, 3),
    FixedorVariableInterestInd TEXT,
    TermInMonths             NUMERIC(7, 2),
    NaicsCode                TEXT,
    NaicsDescription         TEXT,
    FranchiseCode            TEXT,
    FranchiseName            TEXT,
    ProjectCounty            TEXT,
    ProjectState             TEXT,
    SBADistrictOffice        TEXT,
    CongressionalDistrict   TEXT,
    BusinessType             TEXT,
    BusinessAge              TEXT,
    LoanStatus               TEXT NOT NULL,
    PaidInFullDate           DATE,
    ChargeOffDate            DATE,
    GrossChargeOffAmount     NUMERIC(18, 2),
    RevolverStatus           TEXT,
    JobsSupported            INTEGER,
    CollateralInd            TEXT,
    SoldSecMrktInd           TEXT,
    source_file              TEXT NOT NULL,

    CONSTRAINT chk_stg_loan_status
        CHECK (LoanStatus IN ('PIF', 'CHGOFF', 'EXEMPT', 'CANCLD', 'COMMIT')),
    CONSTRAINT chk_stg_source_file
        CHECK (source_file IN ('FY2010-2019', 'FY2020-2026'))
);

COMMENT ON TABLE staging.loans_clean IS
    'Cleaned SBA 7(a) extracts. One row per loan after Python de-duplication. loan_key is a load-order surrogate, not a business identifier.';

CREATE TABLE IF NOT EXISTS analytics.dim_date (
    date_key         INTEGER PRIMARY KEY,
    full_date        DATE,
    day              INTEGER,
    month            INTEGER,
    quarter          INTEGER,
    year             INTEGER,
    sba_fiscal_year  INTEGER,
    is_unknown       BOOLEAN NOT NULL DEFAULT FALSE,

    CONSTRAINT chk_dim_date_unknown
        CHECK (is_unknown = (date_key = 0))
);

COMMENT ON TABLE analytics.dim_date IS
    'Date spine 1996-10-04 to 2027-04-05. Key 0 is the Unknown date. SBA fiscal year runs Oct-Sep.';

INSERT INTO analytics.dim_date (date_key, full_date, is_unknown)
VALUES (0, NULL, TRUE)
ON CONFLICT (date_key) DO NOTHING;

CREATE TABLE IF NOT EXISTS analytics.dim_business (
    business_key       BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    business_type      TEXT NOT NULL,
    business_age       TEXT NOT NULL,
    naics_code         TEXT NOT NULL,
    naics_description  TEXT NOT NULL,
    franchise_code     TEXT NOT NULL,
    franchise_name     TEXT NOT NULL,

    CONSTRAINT uq_dim_business UNIQUE (
        business_type, business_age, naics_code,
        naics_description, franchise_code, franchise_name
    )
);

COMMENT ON TABLE analytics.dim_business IS
    'Business profile: type, age, NAICS and franchise. Expected 46,714 rows after trim and Unknown fill.';

CREATE TABLE IF NOT EXISTS analytics.dim_location (
    location_key          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    project_state         TEXT NOT NULL,
    project_county        TEXT NOT NULL,
    congressional_district TEXT NOT NULL,
    sba_district_office   TEXT NOT NULL,

    CONSTRAINT uq_dim_location UNIQUE (
        project_state, project_county,
        congressional_district, sba_district_office
    )
);

COMMENT ON TABLE analytics.dim_location IS
    'Project location for BQ03. Expected 5,655 rows. Does not include LocationID or borrower address.';

CREATE TABLE IF NOT EXISTS analytics.dim_lender (
    lender_key        BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    location_id       TEXT NOT NULL UNIQUE,
    bank_name         TEXT NOT NULL,
    bank_fdic_number  TEXT NOT NULL,
    bank_ncua_number  TEXT NOT NULL,
    bank_city         TEXT NOT NULL,
    bank_state        TEXT NOT NULL,
    bank_zip          TEXT NOT NULL
);

COMMENT ON TABLE analytics.dim_lender IS
    'Lender dimension. location_id is SBA''s unique lender ID code, not a geography. Expected 3,439 rows including UNKNOWN.';

CREATE TABLE IF NOT EXISTS analytics.dim_program (
    program_key             BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    program                 TEXT NOT NULL,
    processing_method       TEXT NOT NULL,
    fixed_or_variable_ind   TEXT NOT NULL,
    interest_type           TEXT NOT NULL,
    revolver_raw            TEXT NOT NULL,
    revolver_status         TEXT NOT NULL,

    CONSTRAINT uq_dim_program UNIQUE (
        program, processing_method, fixed_or_variable_ind, revolver_raw
    )
);

COMMENT ON TABLE analytics.dim_program IS
    'Program, processing method, interest type and revolver status. Expected 91 rows. Revolver Y/N decoded to Revolver/Term.';

CREATE TABLE IF NOT EXISTS analytics.fact_loan (
    loan_key                     BIGINT PRIMARY KEY,
    approval_date_key            INTEGER NOT NULL REFERENCES analytics.dim_date (date_key),
    first_disbursement_date_key  INTEGER NOT NULL REFERENCES analytics.dim_date (date_key),
    paid_in_full_date_key        INTEGER NOT NULL REFERENCES analytics.dim_date (date_key),
    charge_off_date_key          INTEGER NOT NULL REFERENCES analytics.dim_date (date_key),
    as_of_date_key               INTEGER NOT NULL REFERENCES analytics.dim_date (date_key),
    business_key                 BIGINT NOT NULL REFERENCES analytics.dim_business (business_key),
    location_key                 BIGINT NOT NULL REFERENCES analytics.dim_location (location_key),
    lender_key                   BIGINT NOT NULL REFERENCES analytics.dim_lender (lender_key),
    program_key                  BIGINT NOT NULL REFERENCES analytics.dim_program (program_key),

    gross_approval               NUMERIC(18, 2),
    sba_guaranteed_approval      NUMERIC(18, 2),
    initial_interest_rate        NUMERIC(6, 3),
    term_months                  NUMERIC(7, 2),
    gross_charge_off_amount      NUMERIC(18, 2),
    jobs_supported               INTEGER,

    loan_status                  TEXT NOT NULL,
    collateral_ind               TEXT NOT NULL,
    sold_sec_mrkt_ind            TEXT NOT NULL,
    source_file                  TEXT NOT NULL,

    CONSTRAINT chk_fact_loan_status
        CHECK (loan_status IN ('PIF', 'CHGOFF', 'EXEMPT', 'CANCLD', 'COMMIT')),
    CONSTRAINT chk_fact_source_file
        CHECK (source_file IN ('FY2010-2019', 'FY2020-2026'))
);

COMMENT ON TABLE analytics.fact_loan IS
    'One row per cleaned loan, 947,863 rows. Missing measure values stay null. EXEMPT, COMMIT and CANCLD are not outcome events.';

CREATE INDEX IF NOT EXISTS idx_fact_loan_status
    ON analytics.fact_loan (loan_status);

CREATE INDEX IF NOT EXISTS idx_fact_loan_approval_date
    ON analytics.fact_loan (approval_date_key);

CREATE INDEX IF NOT EXISTS idx_fact_loan_program
    ON analytics.fact_loan (program_key);