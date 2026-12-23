# Data Cleaning Log

**Project:** End-to-End Business Intelligence Solution – FinTech  
**Organisation:** MaMo TechnoLabs  
**Author:** Rishi Asodia  
**Date:** 22 December 2026  
**Stage:** Week 2 – data collection and cleaning pipeline  
**Notebook:** `notebook/data_cleaning.ipynb`  
**Output:** `data/processed/loans_clean.csv`  
**Related documents:** `dataset_documentation.md`, `business_questions.md`, `kpi_definitions.md`

## 1. Purpose

This log records what the cleaning notebook does, what it changed, and what it deliberately left alone. It is the audit trail for the cleaned loan file used in later analysis.

The notebook is reproducible from the raw files. It does not edit them.

## 2. Inputs

| File | Rows | Columns | Period | Role |
|---|---:|---:|---|---|
| `data/raw/train.csv` | 403,644 | 42 | FY2020–FY2026 | Raw SBA 7(a) extract |
| `data/raw/test.csv` | 545,751 | 42 | FY2010–FY2019 | Raw SBA 7(a) extract |
| `data/raw/data_dictionary.xlsx` | 42 fields | 2 | — | Field names and definitions; sheet `7(a) Data Dictionary` |

The file names are misleading. `train.csv` and `test.csv` are fiscal-year slices, not a machine-learning train/test split. The cleaning step combines them and keeps a `source_file` column so the origin of each row remains visible.

The raw files are SBA 7(a) FOIA extracts used as a proxy for the startup's loan book. The exact download source and date are not recorded in the repository yet. That provenance item still needs mentor confirmation.

## 3. Output

`data/processed/loans_clean.csv`:

- 947,863 rows
- 43 columns: the 42 original fields plus `source_file`
- 0 exact duplicate rows
- all original statuses retained
- no imputed values
- raw files unchanged

## 4. Pipeline steps

1. **Load with explicit types.** `BorrZip`, `BankZip` and `NaicsCode` are read as strings so leading zeros survive. The five date fields are also read as strings before parsing.
2. **Label the source.** Rows from `train.csv` get `source_file = "FY2020-2026"`; rows from `test.csv` get `source_file = "FY2010-2019"`.
3. **Combine.** The two frames are concatenated into one loan table with 949,395 rows before cleaning.
4. **Normalise the status value.** The raw value `P I F` is replaced with `PIF`. No other status value is recoded. `CANCLD`, `CHGOFF`, `COMMIT` and `EXEMPT` stay as they are.
5. **Parse dates.** `ApprovalDate`, `FirstDisbursementDate`, `PaidInFullDate`, `ChargeOffDate` and `AsOfDate` are parsed with `format="%Y-%m-%d"` and `errors="coerce"`. Values that do not match become null; they are not filled.
6. **Remove exact duplicates.** `drop_duplicates()` removes 1,532 rows that match another row on every column. No fuzzy matching or candidate-key rule is applied at this stage.
7. **Report missing values.** The notebook prints the 15 columns with the most missing values. No column is imputed or dropped.
8. **Save.** The cleaned frame is written to `data/processed/loans_clean.csv` without the pandas index.

## 5. Row counts

| Source | Raw rows | Exact duplicates removed | Cleaned rows |
|---|---:|---:|---:|
| FY2020–FY2026 (`train.csv`) | 403,644 | 396 | 403,248 |
| FY2010–FY2019 (`test.csv`) | 545,751 | 1,136 | 544,615 |
| **Total** | **949,395** | **1,532** | **947,863** |

The duplicate counts by source are the difference between the raw and cleaned counts for each file. The notebook removes duplicates after concatenation, so the total is the authoritative figure.

## 6. Status distribution after cleaning

| `LoanStatus` | Loans | Share of all rows | Treatment in analysis |
|---|---:|---:|---|
| `PIF` | 471,986 | 49.80% | Resolved success |
| `EXEMPT` | 293,025 | 30.91% | Unresolved; exclude from outcome rates |
| `CANCLD` | 118,579 | 12.51% | Cancelled; exclude from outcome rates |
| `CHGOFF` | 42,756 | 4.51% | Resolved failure |
| `COMMIT` | 21,517 | 2.27% | Undisbursed; exclude from outcome rates |
| **Total** | **947,863** | **100.00%** | |

Resolved loans: 514,742 (`PIF` + `CHGOFF`), or 54.31% of all rows.

Count-based charge-off rate among resolved loans: **8.31%** (`42,756 / 514,742`).

Count-based PIF rate among resolved loans: **91.69%** (`471,986 / 514,742`).

These are count-based figures. Amount-based rates are defined separately in `kpi_definitions.md` and are not calculated in this cleaning step.

## 7. Date ranges

| Field | Non-null | Minimum | Maximum | Notes |
|---|---:|---|---|---|
| `ApprovalDate` | 947,863 | 2009-10-01 | 2026-09-30 | Covers FY2010–FY2026 |
| `FirstDisbursementDate` | 807,501 | 1996-10-04 | 2027-04-05 | 468 rows before approval; 5 after `AsOfDate` |
| `PaidInFullDate` | 471,987 | 2009-11-01 | 2026-08-31 | 4 rows before approval; 1 `EXEMPT` row has a value |
| `ChargeOffDate` | 42,735 | 2010-06-15 | 2026-10-01 | 21 `CHGOFF` rows are blank; 20 rows after `AsOfDate` |
| `AsOfDate` | 947,863 | 2026-09-30 | 2026-09-30 | One snapshot date for all rows |

`ApprovalFY` runs from 2010 to 2026.

The out-of-range dates are recorded, not corrected. Some may be data-entry errors; others may reflect disbursement or charge-off activity close to the snapshot boundary. They need a decision before modelling:

- `FirstDisbursementDate` earlier than `ApprovalDate` (468 rows)
- `FirstDisbursementDate` later than `AsOfDate` (5 rows)
- `PaidInFullDate` earlier than `ApprovalDate` (4 rows)
- `ChargeOffDate` later than `AsOfDate` (20 rows)
- `PaidInFullDate` on one `EXEMPT` row
- 21 `CHGOFF` rows with no `ChargeOffDate`

## 8. Missing values

Top 15 columns by missing count after cleaning:

| Column | Missing rows |
|---|---:|
| `BankNCUANumber` | 918,573 |
| `ChargeOffDate` | 905,128 |
| `FranchiseName` | 851,959 |
| `FranchiseCode` | 851,678 |
| `SoldSecMrktInd` | 698,379 |
| `PaidInFullDate` | 475,876 |
| `FirstDisbursementDate` | 140,362 |
| `BankFDICNumber` | 82,158 |
| `BusinessAge` | 2,053 |
| `BusinessType` | 77 |
| `JobsSupported` | 63 |
| `CongressionalDistrict` | 59 |
| `BorrName` | 32 |
| `InitialInterestRate` | 8 |
| `FixedorVariableInterestInd` | 8 |

Most of the large counts are structural. `ChargeOffDate` is blank for loans that were not charged off; `PaidInFullDate` is blank for loans that were not paid in full. `BankNCUANumber`, `FranchiseName`, `FranchiseCode` and `SoldSecMrktInd` are not used in the current business questions.

The fields that matter for later analysis have small but non-zero gaps: `BusinessAge` (2,053), `BusinessType` (77), `JobsSupported` (63), `InitialInterestRate` (8) and `FixedorVariableInterestInd` (8). These are left as null and must be reported with any segment result.

## 9. Decisions made

- Keep all five statuses in the cleaned file. Filter to `PIF` and `CHGOFF` only when calculating outcomes.
- Do not impute outcome fields, amounts, dates or categorical fields.
- Do not drop unresolved, cancelled or undisbursed loans in this step.
- Remove exact duplicates only. Do not merge near-duplicates without a documented rule.
- Preserve `BorrZip`, `BankZip` and `NaicsCode` as strings so leading zeros are not lost.
- Keep `source_file` so every row can be traced to its original extract.
- Do not modify the raw CSV files.
- Record date anomalies instead of silently correcting them.

## 10. Open issues

- Confirm the raw data source and the mentor's approval of the proxy dataset.
- Confirm the loan grain and a usable identifier. The dictionary has no `Loan_ID`. Exact duplicates are removed, but candidate-key duplicates have not been tested.
- Decide how to treat the 21 `CHGOFF` rows with no `ChargeOffDate`.
- Decide how to treat the out-of-range dates listed in section 7.
- Confirm whether `GrossChargeOffAmount` is principal only or includes interest and fees.
- Confirm whether FY2026 is complete. `ApprovalDate` ends on 2026-09-30, the same date as `AsOfDate`.
- Decide how to report missing `BusinessAge`, `BusinessType` and `JobsSupported` in segment analysis.
- Update `dataset_documentation.md` with the date ranges and cleaned counts in this log.

## 11. How to rerun

From the `notebook/` directory:

```bash
jupyter nbconvert --to notebook --execute data_cleaning.ipynb --inplace
```

Or open `data_cleaning.ipynb` and run all cells.

Requirements:

- raw files present in `../data/raw/`
- `../data/processed/` exists
- pandas installed
- enough memory for the combined file

The notebook overwrites `data/processed/loans_clean.csv`. It does not write to the raw data folder.
