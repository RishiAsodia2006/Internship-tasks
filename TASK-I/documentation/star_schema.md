# Star Schema Design

**Author:** Rishi Asodia  
**Date:** 22 December 2026  
**Project:** End-to-End Business Intelligence Solution – FinTech  
**Related documents:** `dataset_documentation.md`, `data_cleaning_log.md`, `kpi_definitions.md`, `business_questions.md`

## 1. Purpose and scope

This document defines the star schema for the cleaned SBA 7(a) loan data. Python cleans the raw extracts and writes `data/processed/loans_clean.csv`. SQL loads that file into staging and builds the dimensions and fact table used by the dashboards.

The target database is PostgreSQL. SQL runs in three layers: `raw`, `staging` and `analytics`. The raw layer holds the original CSV files outside the database; no raw tables are created in `01_schema.sql` because cleaning already happens in Python.

## 2. Grain and keys

`Fact_Loan` has one row per cleaned loan. The cleaned file has 947,863 rows and 43 columns. Exact duplicates were removed in Week 2, leaving zero exact duplicate rows.

The source has no `Loan_ID`. Staging adds `loan_key` as an identity column. It is a surrogate key, not a business identifier. Its value depends on load order, so reloading the schema means truncating and reloading staging and analytics together.

Each dimension uses either a surrogate identity key or a natural key:

- `Dim_Date` uses `date_key` in `YYYYMMDD` format, with key `0` reserved for unknown.
- `Dim_Business`, `Dim_Location`, `Dim_Lender` and `Dim_Program` use surrogate identity keys and unique business-key constraints.
- `Dim_Lender` has `location_id` as its natural key. It is unique after the Unknown row is added.

## 3. Table map

| Table | Grain | Key | Cleaned rows | Source columns |
|---|---|---|---:|---|
| `staging.loans_clean` | One row per cleaned loan | `loan_key` (identity) | 947,863 | All 42 raw fields + `source_file` |
| `analytics.dim_date` | One row per calendar date | `date_key` (YYYYMMDD) | Date spine 1996-10-04 to 2027-04-05, plus unknown | `ApprovalDate`, `FirstDisbursementDate`, `PaidInFullDate`, `ChargeOffDate`, `AsOfDate` |
| `analytics.dim_business` | One row per business profile | `business_key` (identity) | 46,714 | `BusinessType`, `BusinessAge`, `NaicsCode`, `NaicsDescription`, `FranchiseCode`, `FranchiseName` |
| `analytics.dim_location` | One row per project location | `location_key` (identity) | 5,655 | `ProjectState`, `ProjectCounty`, `CongressionalDistrict`, `SBADistrictOffice` |
| `analytics.dim_lender` | One row per lender | `lender_key` (identity) | 3,439 | `LocationID`, `BankName`, `BankFDICNumber`, `BankNCUANumber`, `BankCity`, `BankState`, `BankZip` |
| `analytics.dim_program` | One row per program combination | `program_key` (identity) | 91 | `Program`, `ProcessingMethod`, `FixedorVariableInterestInd`, `RevolverStatus` |
| `analytics.fact_loan` | One row per cleaned loan | `loan_key` | 947,863 | Measures, dimension keys and degenerate attributes |

Dimension row counts were measured on `loans_clean.csv` after trimming text fields and replacing blanks with `Unknown`. Trimming is needed because `NaicsDescription` has 215,634 rows with leading or trailing spaces; that reduces `dim_business` from 57,391 to 46,714 distinct profiles.

## 4. Dimensions

### `dim_date`

A date spine covers 1996-10-04 to 2027-04-05. Those are the minimum and maximum values across all five date fields in the cleaned data. Columns include `full_date`, `day`, `month`, `quarter`, `year` and `sba_fiscal_year`.

SBA fiscal years run from 1 October to 30 September. For dates in October, November or December, `sba_fiscal_year` is the calendar year plus 1. For January to September, it equals the calendar year. This matches the `ApprovalFY` field in the source.

Key `0` is the Unknown date row. It is seeded by `01_schema.sql`. Every fact date foreign key is `NOT NULL` and points to key `0` when the source date is missing.

`Fact_Loan` uses five role-playing foreign keys to `dim_date`:

- `approval_date_key`
- `first_disbursement_date_key`
- `paid_in_full_date_key`
- `charge_off_date_key`
- `as_of_date_key`

`AsOfDate` is `2026-09-30` for every row, so `as_of_date_key` is constant.

### `dim_business`

Holds business type, business age, NAICS code and description, franchise code and name. Missing values are replaced with `Unknown` or `Not Applicable` before distinct profiles are generated. Two-digit NAICS can be derived from `naics_code` for industry rollups.

### `dim_location`

Holds the project location: state, county, congressional district and SBA district office. This dimension answers BQ03, which asks where lending activity is highest.

Borrower name, borrower street, borrower address and `BorrState` stay out of the analytics dimensions. They identify the applicant rather than the project location and are not needed for the five business questions.

`LocationID` is not in this table. It is a lender identifier, not a geography.

### `dim_lender`

Holds `LocationID` plus bank name, FDIC number, NCUA number and bank city, state and ZIP. The dictionary describes `LocationID` as SBA's unique lender ID code. Profiling confirmed that each `LocationID` maps to exactly one `BankName`, so it is the natural key.

There are 3,438 non-null `LocationID` values and one missing value. The missing lender gets an `UNKNOWN` row, giving 3,439 rows in total.

Bank FDIC number is null on 82,158 rows and NCUA number is null on 918,573 rows. Most loans are bank loans; credit-union loans are fewer, and some lender identifiers carry neither number. Store missing numbers as `Unknown`, not zero.

### `dim_program`

Holds `Program`, `ProcessingMethod`, interest type and revolver status. `Program` is `7A` for all 947,863 rows. `ProcessingMethod` has 30 values, including SBA Express Program (413,783 rows) and Preferred Lenders Program (397,700 rows).

The raw interest flag `F`/`V` is decoded to `Fixed`/`Variable`. The raw revolver flag `Y`/`N` is decoded to `Revolver`/`Term`, and the raw values are kept in separate columns.

The dictionary defines `RevolverStatus` as `0 = Term` and `1 = Revolver`, but the cleaned data contains `Y` and `N`. The SQL maps `Y` to Revolver and `N` to Term, and records the raw value beside the decoded value.

## 5. Fact table

`Fact_Loan` stores six additive or semi-additive measures:

| Measure | Source column | Null rule |
|---|---|---|
| `gross_approval` | `GrossApproval` | Keep source nulls |
| `sba_guaranteed_approval` | `SBAGuaranteedApproval` | Keep source nulls |
| `initial_interest_rate` | `InitialInterestRate` | 8 source nulls, keep as null |
| `term_months` | `TermInMonths` | Keep source nulls |
| `gross_charge_off_amount` | `GrossChargeOffAmount` | Null for non-`CHGOFF` loans and 21 `CHGOFF` rows with no amount; do not set to zero |
| `jobs_supported` | `JobsSupported` | 63 source nulls, keep as null; self-reported by lender |

Degenerate attributes stay in the fact table:

- `loan_status`, checked against the five allowed values
- `collateral_ind`
- `sold_sec_mrkt_ind`
- `source_file`, checked against `FY2010-2019` and `FY2020-2026`

No separate status dimension is created because the brief asks for `Dim_Date`, `Dim_Business`, `Dim_Location`, `Dim_Lender` and `Dim_Program`.

## 6. Build order

1. `sql/01_schema.sql` — schemas, types, keys, constraints and indexes
2. `sql/02_load.sql` — load `loans_clean.csv` into `staging.loans_clean` (not stored in Git; create it from `how_to_setup.md`, step 3)
3. `sql/03_dimensions.sql` — build the five dimensions
4. `sql/04_fact.sql` — build `analytics.fact_loan`
5. `sql/05_quality_checks.sql` — validate row counts, keys and KPI totals
6. `sql/06_kpi_views.sql` — create views that follow `kpi_definitions.md`

## 7. Validation

After loading, check that:

- `staging.loans_clean` and `analytics.fact_loan` each have 947,863 rows.
- Every dimension key is unique and not null.
- Every fact foreign key resolves to a dimension row.
- Fact status counts match staging: PIF 471,986; CHGOFF 42,756; EXEMPT 293,025; CANCLD 118,579; COMMIT 21,517.
- The resolved view returns a count-based charge-off rate of 8.31%.
- `dim_lender` has one row per `LocationID` plus one `UNKNOWN` row.

## 8. Open issues

These are inherited from cleaning and still need decisions:

- No `Loan_ID` or other documented business key.
- 468 `FirstDisbursementDate` values before `ApprovalDate` and 5 after `AsOfDate`.
- 4 `PaidInFullDate` values before `ApprovalDate` and 1 `PaidInFullDate` on an `EXEMPT` row.
- 20 `ChargeOffDate` values after `AsOfDate` and 21 `CHGOFF` rows with no `ChargeOffDate`.
- `RevolverStatus` dictionary mismatch (`0`/`1` vs `Y`/`N`).
- Whether FY2026 is complete.
- Whether `GrossChargeOffAmount` includes interest and fees.
