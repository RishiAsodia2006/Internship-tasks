# KPI Definitions

**Project:** End-to-End Business Intelligence Solution – FinTech  
**Organisation:** MaMo TechnoLabs  
**Author:** Rishi Asodia  
**Date:** 18 December 2026  
**Status:** Draft; formulas to be checked against the data  
**Related documents:** `business_questions.md`, `business_understanding.md`, `dataset_documentation.md`

## 1. Conventions

- **Grain:** one row per loan record after de-duplication. The exact identifier is still to be confirmed because the dictionary has no `Loan_ID`.
- **Time basis:** `ApprovalFY` unless a KPI says otherwise.
- **Currency:** US dollars, nominal. No inflation adjustment.
- **Population:** state the population with every KPI: all records, resolved loans, a segment, or a fiscal year.
- **Resolved loans:** `LoanStatus` is `PIF` or `CHGOFF`.
- **Count-based and amount-based rates are separate.** Do not mix the numerator from one with the denominator from the other.
- **Rounding:** keep full precision in calculations; round only for display.

Notation used below:

- `N` = number of loan records in the selected population.
- `N_PIF`, `N_CHGOFF`, `N_EXEMPT`, `N_CANCLD`, `N_COMMIT` = counts by status.
- `A` = `SUM(GrossApproval)`.
- `A_res` = `SUM(GrossApproval)` for `PIF` and `CHGOFF` loans only.
- `CO` = `SUM(GrossChargeOffAmount)` for `CHGOFF` loans only.
- `G` = `SUM(SBAGuaranteedApproval)`.

## 2. Status definitions

| Status | Meaning | Treatment |
|---|---|---|
| `PIF` | Paid in full | Resolved success for outcome rates |
| `CHGOFF` | Charged off | Resolved failure for outcome rates |
| `EXEMPT` | Disbursed but not cancelled, paid in full or charged off; exempt from FOIA disclosure | Unresolved; exclude from outcome denominators |
| `COMMIT` | Undisbursed commitment | Not a completed loan; exclude from outcome rates |
| `CANCLD` | Cancelled | Not a completed loan; exclude from outcome rates |

## 3. Core KPIs

| KPI | Formula | Population / grain | Source fields | Notes |
|---|---|---|---|---|
| Total Loans | `N` | Loan records in the selected population | `LoanStatus` | State whether cancelled and undisbursed loans are included |
| Total Approved Amount | `A` | Same population | `GrossApproval` | Approved amount, not confirmed disbursement |
| Average Loan Amount | `A / N` | Loans with non-null `GrossApproval` | `GrossApproval` | Report the count used |
| Total PIF Loans | `N_PIF` | All records | `LoanStatus` | Count only |
| Total CHGOFF Loans | `N_CHGOFF` | All records | `LoanStatus` | Count only |
| Charge-off Rate (count) | `N_CHGOFF / (N_PIF + N_CHGOFF)` | Resolved loans | `LoanStatus` | Main outcome KPI |
| PIF Rate (count) | `N_PIF / (N_PIF + N_CHGOFF)` | Resolved loans | `LoanStatus` | Complements the charge-off rate |
| Total Charge-off Amount | `CO` | `CHGOFF` loans | `GrossChargeOffAmount` | Confirm what the amount includes |
| Charge-off Rate (amount) | `CO / A_res` | Resolved loans | `GrossChargeOffAmount`, `GrossApproval` | Different from the count-based rate |
| Average Loan Term | `AVG(TermInMonths)` | Loans with non-null term | `TermInMonths` | Report the median as well |
| Jobs Supported | `SUM(JobsSupported)` | Loans with non-null values | `JobsSupported` | Self-reported by the lender, not audited |
| Guaranteed Share | `G / A` | Same population | `SBAGuaranteedApproval`, `GrossApproval` | Proxy-context KPI, not a startup KPI |

## 4. Supporting KPIs

| KPI | Formula | Use |
|---|---|---|
| Resolved Share | `(N_PIF + N_CHGOFF) / N` | Shows how much of the portfolio has an outcome |
| Unresolved Share | `N_EXEMPT / N` | Shows censoring; important for recent years |
| Cancelled Share | `N_CANCLD / N` | Shows applications that did not become loans |
| Committed Share | `N_COMMIT / N` | Shows undisbursed commitments |
| Charge-off Severity | `CO / SUM(GrossApproval for CHGOFF)` | Average share of the approved amount lost on charged-off loans |
| Vintage Charge-off Rate | Charge-off rate by `ApprovalFY` | Separates older and newer loan cohorts |
| Year-over-year Approval Growth | `(A_t - A_{t-1}) / A_{t-1}` | Growth in approved amount; label incomplete years |
| Industry Share | `SUM(GrossApproval for industry) / A` | Portfolio concentration by NAICS |
| State Share | `SUM(GrossApproval for state) / A` | Portfolio concentration by state |
| Industry HHI | `SUM(industry_share^2)` | Concentration summary; compare like with like |
| State HHI | `SUM(state_share^2)` | Concentration summary; compare like with like |

## 5. Calculation rules

1. **De-duplicate first.** Confirm exact duplicates and near-duplicates before quoting counts. Record the rule.
2. **Use one population per rate.** The numerator and denominator must come from the same population.
3. **Keep unresolved loans out of outcome rates.** `EXEMPT`, `COMMIT` and `CANCLD` are not successes or failures.
4. **Do not sum charge-off amounts for non-charged-off loans.** `CO` uses `CHGOFF` rows only.
5. **Report count and amount versions separately.** A count-based charge-off rate and an amount-based rate answer different questions.
6. **Show `n` with every rate.** Flag segments below an agreed minimum, for example 30 resolved loans.
7. **Do not silently drop missing values.** Report the denominator and the missing count.
8. **Use `ApprovalFY` for time series.** Do not mix approval year with calendar year or with the snapshot date.
9. **Treat amounts as nominal USD.** Do not add inflation adjustments unless the method is documented.
10. **Reconcile totals.** KPI totals must match the raw status counts after the documented cleaning steps.
11. **Freeze definitions.** The notebook, SQL and Power BI dashboard must use the same formulas.
12. **Separate actual and predicted.** Model scores are not actual outcomes and must not enter historical KPIs.

## 6. KPI quality checks

- Status totals add up to `N`.
- `PIF + CHGOFF + EXEMPT + COMMIT + CANCLD = N`.
- Count-based rates sum to 100% for `PIF` and `CHGOFF` among resolved loans.
- Amount-based numerator and denominator use the same resolved population.
- `GrossApproval` has no unexplained negative or zero values.
- `GrossChargeOffAmount` is non-null for `CHGOFF` rows, or the missing count is documented.
- `TermInMonths` has no unexplained zero or negative values.
- `JobsSupported` missing values are reported, not filled with zero.
- FY2026 is marked incomplete if the data supports that conclusion.
- Every KPI in the dashboard matches the notebook or SQL definition.

## 7. Open decisions

- Confirm the loan grain and a usable identifier.
- Confirm whether `GrossChargeOffAmount` is principal only or includes interest and fees.
- Confirm whether `COMMIT` and `CANCLD` belong in "Total Loans" or only in the status funnel.
- Set the minimum `n` for publishing a segment rate.
- Confirm whether census regions are needed for BQ03.
- Confirm whether FY2026 is complete.
- Confirm how to treat missing `JobsSupported`.
