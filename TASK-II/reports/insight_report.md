# Insight Report: SBA 7(a) Lending Proxy

**Author:** Rishi Asodia  
**Date:** 23 December 2026  
**Project:** End-to-end Business Intelligence Solution – FinTech, MaMo TechnoLabs  
**Dashboard:** `dashboard/FinTech_BI.pbix` (local)  
**Data:** `data/processed/loans_clean.csv`, loaded into PostgreSQL database `task_i_bi`

## 1. Purpose and scope

This report answers the business questions in `documentation/business_questions.md` using the cleaned SBA 7(a) extracts and the SQL views in `analytics`. The startup has no loan data of its own, so the SBA data is a proxy for a micro-lending portfolio serving small shop owners. The figures here describe SBA-guaranteed bank loans, not the startup's customers.

The official internship brief asks for a cleaning pipeline, a star-schema SQL model, an interactive dashboard, and an insight report supported by at least one statistical test (p-value or confidence interval). It does not ask for a trained machine-learning model, so BQ07 is not a portal requirement. A simple logistic-regression baseline was added as supplementary analysis in `models/model.ipynb` with a model card in `models/model_card.md`; it is not a required deliverable and is not production-ready. The Predictive Analytics page in the dashboard shows this model's results on the test loans.

## 2. Portfolio summary

Source figures come from `analytics.v_kpi_summary`.

| KPI | Value |
|---|---:|
| Total loan records | 947,863 |
| Total approved amount | $418,390,450,311.00 |
| Average loan amount | $441,403.93 |
| Total `PIF` | 471,986 |
| Total `CHGOFF` | 42,756 |
| Resolved loans (`PIF` + `CHGOFF`) | 514,742 |
| Resolved share of all records | 54.31% |
| Charge-off rate (count of resolved loans) | 8.31% |
| PIF rate (count of resolved loans) | 91.69% |
| Total charge-off amount | $6,466,273,054.46 |
| Charge-off rate (amount, resolved denominator) | 3.39% |
| Average loan term | 128.43 months |
| Jobs supported (lender-reported) | 10,076,753 |
| SBA guaranteed share of approved amount | 74.75% |

Status counts after removing 1,532 exact duplicates from 949,395 raw rows:

| Status | Count | Share | Treatment |
|---|---:|---:|---|
| `PIF` | 471,986 | 49.79% | Resolved success |
| `EXEMPT` | 293,025 | 30.91% | Unresolved, excluded from outcome rates |
| `CANCLD` | 118,579 | 12.51% | Cancelled, excluded |
| `CHGOFF` | 42,756 | 4.51% | Resolved failure |
| `COMMIT` | 21,517 | 2.27% | Undisbursed, excluded |

Count-based and amount-based charge-off rates differ (8.31% vs 3.39%) because charged-off loans are smaller on average than loans paid in full. Both are reported separately throughout.

## 3. Answers to the business questions

### BQ01: Lending volume over time

Approved amount rose from $12.34bn in FY2010 to a peak of $37.28bn in FY2025 (78,025 loans). Loan count peaked in FY2024 at 70,211 and fell to 56,101 in FY2026. Amounts are nominal USD.

Recent years are not comparable with older years. Resolved share drops from 83.91% in FY2010 and 62.56% in FY2019 to 20.17% in FY2023, 3.92% in FY2025 and 0.42% in FY2026. Most FY2020–FY2026 records are `EXEMPT` (61.09% of that file, against 8.57% in FY2010–FY2019). Any trend that treats recent volume or recent charge-off rates as complete will be wrong.

### BQ02: Industry mix

The largest single industry line by approved amount is Hotels (except Casino Hotels) and Motels at $31.20bn (7.46% of total approved amount, 14,496 loans, 2.58% charge-off among 7,647 resolved loans). Full-Service Restaurants follow at $18.01bn (4.30%, 10.14% charge-off among 18,893 resolved loans) and Limited-Service Restaurants at $11.37bn (2.72%, 10.75% among 13,341). Offices of Dentists at $10.20bn (2.44%) has a 2.95% charge-off rate among 8,911 resolved loans.

Lodging and dental practices carry large approved amounts with low observed charge-off rates. Restaurants carry lower amounts and roughly four times the charge-off rate. This is an association with NAICS category, not a credit rule.

### BQ03: Geography

California leads by approved amount at $63.26bn (15.12% of total, 114,899 loans, 8.30% charge-off among 61,802 resolved loans). Texas is next at $43.00bn (10.28%, 10.69% among 38,342) and Florida at $28.87bn (6.90%, 13.06% among 25,910). Among states with at least 1,000 resolved loans, the highest rates are Florida 13.06%, New Jersey 11.47% (n=13,785), New York 10.88% (n=32,398) and Texas 10.69% (n=38,342).

These are US states and territories, not the startup's market. `LocationID` is the SBA lender identifier, so geography uses `ProjectState` and `ProjectCounty`.

### BQ04: Charge-off rate

Among 514,742 resolved loans, 42,756 charged off: 8.31% by count. Measured against the approved amount of those same resolved loans, charge-offs total $6.47bn, or 3.39%. By approval year, the count-based charge-off rate was 9.33% in FY2010, 10.26% in FY2018, 9.88% in FY2019, then 13.90% in FY2022, 18.60% in FY2023 and 11.84% in FY2024. FY2025 (5.78%, 3,061 resolved) and FY2026 (1.27%, 237 resolved) cannot be read as improvements because so few loans have reached an outcome.

### BQ05: Borrower and loan characteristics

Business age, business type, collateral and interest type all show differences in charge-off rate among resolved loans:

- `New Business or 2 years or less`: 14.72% (n=14,359), against `Existing, 5 or more years`: 6.28% (n=175,196) and `Change of Ownership`: 6.08% (n=14,549).
- `INDIVIDUAL`: 8.56% (n=52,502), `CORPORATION`: 8.34% (n=453,386), `PARTNERSHIP`: 4.79% (n=8,825).
- Short scheduled terms have much higher rates: under 36 months 41.68% (n=25,472) and 36–59 months 31.71% (n=27,680), against 60–119 months 7.88% (n=240,343) and 120 months or more 2.00% (n=221,247).

These differences overlap. Term, amount, industry and business age are correlated, so none of these comparisons shows causation.

### BQ06: Loan term and outcome

`TermInMonths` is meant to be the scheduled term agreed at approval, not the realised time to payoff or charge-off. The term bands above show a strong difference in observed charge-off rate, from 41.68% under 36 months to 2.00% at 120 months or more. The difference is consistent with shorter-term loans being a different credit product, not proof that changing the term changes the risk.

The recorded terms also need checking. Among resolved FY2010–FY2019 loans, 86.4% of paid-in-full loans have a term in whole years, against 10.9% of charged-off loans. This suggests that some terms were changed after charge-off, which would exaggerate the difference between the bands. It is a warning sign, not proof.

A hypothesis test on business age is reported in Section 4 because it is the clearer categorical claim for the brief's statistical constraint.

### BQ07: Predictive model

Not required by the official brief, which asks for a statistical test and does not require a classifier. A simple logistic-regression baseline was added as supplementary analysis in `models/model.ipynb` and `models/model_card.md`: on FY2018–FY2019 resolved loans it reached ROC-AUC 0.843 and recall 0.858 at precision 0.208. It flagged 31,414 of 75,345 test loans, and 6,531 of those were charged off.

The model relies mostly on loan term, which may have been changed after charge-off (see BQ06). Without loan term, ROC-AUC falls to 0.686, which is the safer estimate. The Predictive Analytics page in `FinTech_BI.pbix` shows these results. The baseline is not production-ready.

## 4. Statistical test: business age and charge-off

This section supports the claim that charge-off rate varies by business age.

- **Population:** resolved loans only (`PIF` or `CHGOFF`), excluding `Unknown` and `Unanswered` business age. 472,225 loans across 9 business-age categories.
- **H0:** business age and charge-off outcome are independent.
- **H1:** business age and charge-off outcome are associated.
- **Test:** chi-square test of independence on the 9 × 2 contingency table, alpha = 0.05. Expected cell counts are large in every category.
- **Result:** chi-square = 2,287.5311, df = 8, p = 0.0 as reported by `scipy.stats.chi2_contingency` (p < 1e-300). Cramér's V = 0.06960.
- **Difference of interest:** `New Business or 2 years or less` 14.72% (2,113 / 14,359) minus `Change of Ownership` 6.08% (884 / 14,549) = 8.64 percentage points. 95% confidence interval using the normal approximation: 7.94 to 9.34 percentage points.

We reject H0. Business age and charge-off outcome are associated, and the gap between the highest and lowest substantive groups is estimated at 8.64 percentage points with a narrow 95% interval. Cramér's V of 0.070 shows a small effect relative to the size of the dataset; the statistical result is strong, but business age alone explains only a small share of the variation.

The `Unknown` business-age group has a 43.51% charge-off rate (607 / 1,395). Including it raises chi-square to 4,542.1626 (df = 10, Cramér's V = 0.09394) and dominates the result. That group is a missing-data problem in the source extract, not a business segment, so it is excluded from the main conclusion.

The test is associative. It does not show that business age causes charge-off, and it must not be used on its own to reject applicants.

## 5. Recommendations

1. **Review young businesses and short terms more closely.** `New Business or 2 years or less` and terms under 60 months have the highest observed charge-off rates. Use these as review triggers alongside repayment capacity, collateral and loan purpose, not as automatic decline rules.

2. **Fix missing business-age capture.** `Unknown` business age has a 43.51% charge-off rate among 1,395 resolved loans. Check whether missing values come from a particular processing method, lender or year before treating them as a credit signal.

3. **Monitor FY2022–FY2024 vintages separately.** Those years combine higher charge-off rates with low resolved share, so final losses are not yet known. Do not compare FY2025–FY2026 rates directly with FY2010–FY2019.

4. **Report count and amount rates together.** The 8.31% count-based rate and 3.39% amount-based rate tell different parts of the story. Loss forecasting should use amounts; application-level screening uses counts.

5. **Resolve the documented data issues before operational use.** Date anomalies, the `RevolverStatus` dictionary mismatch and the unconfirmed definition of `GrossChargeOffAmount` are listed in Section 6.

## 6. Limitations

- The data is a US SBA 7(a) proxy, not the startup's loan book. Loan sizes, guarantees, regulation and borrower mix all differ.
- 293,025 `EXEMPT` records (30.91% of the cleaned file) have no resolved outcome. `CANCLD` and `COMMIT` are also excluded from outcome rates. Outcome figures describe resolved loans only.
- `AsOfDate` is 2026-09-30 for every row. FY2026 has only 0.42% resolved loans and is incomplete.
- Known date anomalies remain uncorrected: 468 `FirstDisbursementDate` values before approval, 5 after `AsOfDate`, 4 `PaidInFullDate` values before approval, 1 `PaidInFullDate` on an `EXEMPT` row, 20 `ChargeOffDate` values after `AsOfDate`, and 21 `CHGOFF` rows with no charge-off date.
- `RevolverStatus` contains `Y`/`N` in the data, while the dictionary defines `0` = Term and `1` = Revolver. `03_dimensions.sql` decodes `Y` to Revolver and `N` to Term and keeps the raw value.
- Whether `GrossChargeOffAmount` includes interest and fees is unconfirmed. The amount-based charge-off rate uses `SUM(GrossChargeOffAmount)` for `CHGOFF` loans divided by `SUM(GrossApproval)` for resolved loans.
- `JobsSupported` is self-reported by lenders and not audited.
- There is no `Loan_ID`. The warehouse uses a load-order surrogate key (`loan_key`) and exact-duplicate removal of 1,532 rows.
- No causal claim and no production model are made.

## 7. Dashboard and reproducibility

The Power BI report is saved locally at `dashboard/FinTech_BI.pbix`. It reads seven views from `analytics`: `v_kpi_summary`, `v_kpi_by_fy`, `v_kpi_by_industry`, `v_kpi_by_state`, `v_kpi_by_business_age`, `v_kpi_by_business_type` and `v_kpi_by_term_band`. The Predictive Analytics page reads the result files in `models/results/`, which `src/export_model_results.py` creates. The report is not published to Power BI Service because `loans_clean.csv` contains borrower names and street addresses.

To rebuild the warehouse and verify the figures:

1. Run `notebook/data_cleaning.ipynb` to produce `data/processed/loans_clean.csv`.
2. Run the SQL files in order: `01_schema.sql`, `02_load.sql`, `03_dimensions.sql`, `04_fact.sql`, `05_quality_checks.sql`, `06_kpi_views.sql`. `02_load.sql` is not stored in Git; create it from `documentation/how_to_setup.md`, step 3.
3. `05_quality_checks.sql` should return PASS for all 15 checks, including 947,863 staging and fact rows, 46,714 business profiles, 514,742 resolved loans and 8.31% charge-off rate.
4. `SELECT * FROM analytics.v_kpi_summary;` should match the Section 2 table.
