# Dataset Documentation

**Project:** End-to-End Business Intelligence Solution – FinTech  
**Organisation:** MaMo TechnoLabs  
**Author:** Rishi Asodia  
**Date:** 22 December 2026  
**Status:** Draft; update after mentor review

## 1. What this file covers

This document describes the cleaned SBA 7(a) extract used for the project. It covers the two raw files, the cleaning steps, the row counts, the status distribution, missing values, date ranges, the field list, and open data-quality items.

## 2. Source files

| File | Rows | Fields | Fiscal years | Location |
|---|---|---|---|---|
| `train.csv` | 403,644 | 42 | FY2020–FY2026 | `data/raw/train.csv` |
| `test.csv` | 545,751 | 42 | FY2010–FY2019 | `data/raw/test.csv` |

The file names are misleading. They are fiscal-year slices, not a machine-learning train/test split. Both files use the same 42-field schema from `data/raw/data_dictionary.xlsx`, sheet `7(a) Data Dictionary`.

## 3. Cleaning steps

The cleaning notebook is `TASK-I/notebook/data_cleaning.ipynb`. It does the following:

1. Loads both CSVs with string dtypes for `BorrZip`, `BankZip`, `NaicsCode`, and all five date columns so leading zeros are preserved.
2. Adds a `source_file` column (`FY2020-2026` or `FY2010-2019`) to track where each row came from.
3. Normalises raw `P I F` to `PIF`.
4. Parses `ApprovalDate`, `FirstDisbursementDate`, `PaidInFullDate`, `ChargeOffDate`, and `AsOfDate` with `format="%Y-%m-%d", errors="coerce"`.
5. Removes exact duplicate rows.
6. Saves one combined file to `data/processed/loans_clean.csv`.

No rows were dropped for missing values. No values were imputed.

## 4. Row counts

| Step | Rows |
|---|---|
| train.csv loaded | 403,644 |
| test.csv loaded | 545,751 |
| Combined before cleaning | 949,395 |
| Exact duplicates removed | 1,532 |
| Final cleaned rows | 947,863 |

The final file has 43 columns: the 42 original fields plus `source_file`.

After duplicate removal, FY2020–FY2026 has 403,248 rows and FY2010–FY2019 has 544,615 rows. Duplicates are removed after the two files are combined, so the combined total is the authoritative figure.

## 5. Status distribution

| Status | Count | Share of cleaned rows |
|---|---|---|
| PIF | 471,986 | 49.8% |
| EXEMPT | 293,025 | 30.9% |
| CANCLD | 118,579 | 12.5% |
| CHGOFF | 42,756 | 4.5% |
| COMMIT | 21,517 | 2.3% |

Only `PIF` and `CHGOFF` are resolved outcomes. `EXEMPT`, `CANCLD`, and `COMMIT` are unresolved and must stay out of outcome denominators.

Resolved loans total 514,742 (54.31% of cleaned rows). The count-based charge-off rate among resolved loans is 8.31% (42,756 / 514,742), and the count-based PIF rate is 91.69% (471,986 / 514,742).

## 6. Missing values

The fifteen fields with the most missing values after cleaning:

| Field | Missing count |
|---|---|
| BankNCUANumber | 918,573 |
| ChargeOffDate | 905,128 |
| FranchiseName | 851,959 |
| FranchiseCode | 851,678 |
| SoldSecMrktInd | 698,379 |
| PaidInFullDate | 475,876 |
| FirstDisbursementDate | 140,362 |
| BankFDICNumber | 82,158 |
| BusinessAge | 2,053 |
| BusinessType | 77 |
| JobsSupported | 63 |
| CongressionalDistrict | 59 |
| BorrName | 32 |
| InitialInterestRate | 8 |
| FixedorVariableInterestInd | 8 |

Missingness is concentrated in fields that only apply to some loans (franchise, bank identifiers, charge-off dates). `BusinessType` has 77 missing values out of 947,863 rows.

## 7. Date ranges

All five date columns use ISO `YYYY-MM-DD`. Parsing used `errors="coerce"`, so blank values stay null. The table shows the populated values after cleaning.

| Date column | Non-null | Earliest | Latest | Notes |
|---|---:|---|---|---|
| `ApprovalDate` | 947,863 | 2009-10-01 | 2026-09-30 | Covers FY2010–FY2026 |
| `FirstDisbursementDate` | 807,501 | 1996-10-04 | 2027-04-05 | 468 rows before approval; 5 after `AsOfDate` |
| `PaidInFullDate` | 471,987 | 2009-11-01 | 2026-08-31 | 4 rows before approval; 1 `EXEMPT` row has a value |
| `ChargeOffDate` | 42,735 | 2010-06-15 | 2026-10-01 | 21 `CHGOFF` rows are blank; 20 rows after `AsOfDate` |
| `AsOfDate` | 947,863 | 2026-09-30 | 2026-09-30 | One snapshot date for all rows |

`ApprovalFY` runs from 2010 to 2026.

The out-of-range dates are recorded, not corrected:

- `FirstDisbursementDate` before `ApprovalDate`: 468 rows
- `FirstDisbursementDate` after `AsOfDate`: 5 rows
- `PaidInFullDate` before `ApprovalDate`: 4 rows
- `PaidInFullDate` on an `EXEMPT` row: 1 row
- `ChargeOffDate` after `AsOfDate`: 20 rows
- `CHGOFF` rows with no `ChargeOffDate`: 21 rows

These need a decision before modelling. FY2026 may be incomplete; confirm with your mentor before quoting any 2026 trend.

## 8. Field list

The 42 original fields come from the SBA 7(a) data dictionary. The cleaned file adds `source_file`.

| # | Field | Type | Notes |
|---|---|---|---|
| 1 | ApprovalDate | date | |
| 2 | ApprovalFY | integer | Fiscal year of approval |
| 3 | AsOfDate | date | Snapshot date |
| 4 | BankCity | string | |
| 5 | BankFDICNumber | string | Read as string; default numeric inference turns blanks into floats |
| 6 | BankName | string | |
| 7 | BankNCUANumber | string | Read as string; default numeric inference turns blanks into floats |
| 8 | BankState | string | |
| 9 | BankStreet | string | |
| 10 | BankZip | string | Leading zeros preserved when read as string |
| 11 | BorrCity | string | |
| 12 | BorrName | string | |
| 13 | BorrState | string | |
| 14 | BorrStreet | string | |
| 15 | BorrZip | string | Leading zeros preserved when read as string |
| 16 | BusinessAge | string | |
| 17 | BusinessType | string | Individual, Partnership, Corporation |
| 18 | ChargeOffDate | date | Only for CHGOFF loans |
| 19 | CollateralInd | string | |
| 20 | CongressionalDistrict | string | Read as string; default numeric inference turns blanks into floats |
| 21 | FirstDisbursementDate | date | |
| 22 | FixedorVariableInterestInd | string | F or V |
| 23 | FranchiseCode | string | |
| 24 | FranchiseName | string | |
| 25 | GrossApproval | numeric | |
| 26 | GrossChargeOffAmount | numeric | |
| 27 | InitialInterestRate | numeric | |
| 28 | JobsSupported | numeric | Self-reported by lender |
| 29 | LoanStatus | string | PIF, CHGOFF, EXEMPT, COMMIT, CANCLD |
| 30 | LocationID | identifier | SBA lender ID; 1 missing |
| 31 | NaicsCode | string | Leading zeros preserved when read as string |
| 32 | NaicsDescription | string | |
| 33 | PaidInFullDate | date | |
| 34 | ProcessingMethod | string | |
| 35 | Program | string | `7A` for all rows |
| 36 | ProjectCounty | string | |
| 37 | ProjectState | string | |
| 38 | RevolverStatus | string | Actual values are `Y`/`N`; dictionary says 0/1 |
| 39 | SBADistrictOffice | string | |
| 40 | SBAGuaranteedApproval | numeric | |
| 41 | SoldSecMrktInd | string | |
| 42 | TermInMonths | numeric | |
| 43 | source_file | string | FY2020-2026 or FY2010-2019 |

The `Type` column describes how each field should be read for analysis, not always what pandas infers from the CSV. Read identifiers and codes as strings.

The dictionary sheet has 51 rows: 42 field definitions plus 9 blank rows. Filter blanks before using it.

## 9. Data quality issues

- **Status values:** Raw data uses `P I F` (with spaces). The cleaning notebook normalises this to `PIF`.
- **Duplicate rows:** 1,532 exact duplicates were removed from the combined file.
- **Leading zeros:** `BorrZip`, `BankZip`, and `NaicsCode` are stored as strings. Do not convert them to numbers.
- **Missing outcomes:** `EXEMPT`, `COMMIT`, and `CANCLD` are not successes or failures. Do not count them in charge-off or PIF rate denominators.
- **Recent years:** In the cleaned file, FY2020–FY2026 is 61.1% `EXEMPT`, while FY2010–FY2019 is 8.6% `EXEMPT`. Most recent loans have no resolved outcome yet.
- **Date anomalies:** 468 `FirstDisbursementDate` values before `ApprovalDate`, 5 after `AsOfDate`, 4 `PaidInFullDate` values before approval, 20 `ChargeOffDate` values after `AsOfDate`, 21 `CHGOFF` rows with no charge-off date, and 1 `EXEMPT` row with a `PaidInFullDate`. These are recorded, not fixed; see section 7.
- **RevolverStatus mismatch:** The dictionary defines `RevolverStatus` as 0 = Term, 1 = Revolver, but the cleaned data contains `Y` (274,592) and `N` (673,271). Confirm the mapping before using the field.
- **No loan identifier:** The dictionary has no `Loan_ID` field. Confirm a usable grain before joining or deduplicating by loan.
- **FY2026 completeness:** Unclear whether FY2026 is complete. Confirm before drawing time-series conclusions.

## 10. Open items

- [x] Fill in date min/max values for all five date columns.
- [ ] Decide how to treat the out-of-range dates listed in section 7.
- [ ] Confirm the `RevolverStatus` mapping.
- [ ] Confirm dataset provenance (Kaggle vs data.sba.gov).
- [ ] Confirm mentor approval to use SBA 7(a) as a proxy.
- [ ] Confirm startup market, currency, and typical loan size.
- [ ] Identify a usable loan identifier.
- [ ] Confirm whether FY2026 is complete.
- [ ] Reconcile any count changes if the duplicate rule is revised.

## 11. How to use this dataset

- Load `data/processed/loans_clean.csv` with explicit string dtypes for identifier and code columns.
- Keep `BorrZip`, `BankZip`, `NaicsCode`, bank IDs and `CongressionalDistrict` as strings. Default `read_csv` inference turns codes into numbers and loses leading zeros.
- Use `source_file` if you need to separate the two fiscal-year slices.
- For outcome analysis, filter to `LoanStatus` in `["PIF", "CHGOFF"]`.
- Do not treat `EXEMPT`, `COMMIT`, or `CANCLD` as resolved outcomes.
- Do not claim this is startup data. It is an SBA proxy until the startup provides its own data.
