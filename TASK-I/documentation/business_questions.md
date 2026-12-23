# Business Questions

**Project:** End-to-End Business Intelligence Solution – FinTech  
**Organisation:** MaMo TechnoLabs  
**Author:** Rishi Asodia  
**Date:** 18 December 2026  
**Status:** Draft; validate against the data before finalizing  
**Related documents:** `business_understanding.md`, `problem_statement.md`, `kpi_definitions.md`, `dataset_documentation.md`

## 1. How to use this document

Each question ties to a decision someone has to make. The ID follows the brief. A question stays only if the available fields can answer it. Questions that fail the data check will be revised or dropped, with the reason recorded.

The questions are provisional until the Day 4 profile is complete. The main risks are missing fields, unresolved outcomes, small segment sizes and misleading file names.

## 2. Question map

| ID | Business question | Objective | Main decision | Type | Priority |
|---|---|---|---|---|---|
| BQ01 | How have loan count and approved amount changed by fiscal year? | Lending Performance | Growth targets, capacity, whether recent volume is real | Descriptive / time series | P1 |
| BQ02 | Which industries receive the largest share of loans and approved amount? | Portfolio | Sector focus, diversification limits, marketing | Descriptive | P1 |
| BQ03 | Which states have the highest lending activity and how does charge-off vary by state? | Portfolio / Credit Risk | Geographic expansion, regional risk limits | Descriptive / diagnostic | P1 |
| BQ04 | What share of resolved loans is charged off, by count and amount? | Credit Risk | Loss expectations, portfolio health, vintage monitoring | Descriptive | P0 |
| BQ05 | Which borrower and loan characteristics are associated with charge-off? | Credit Risk | Credit policy, target segments, pricing, collateral | Diagnostic | P0 |
| BQ06 | Is loan term associated with loan outcome? | Credit Risk | Term policy, affordability rules | Statistical test | P0 |
| BQ07 | Can approval-time information predict charge-off? | Predictive Analytics | Review priority, risk-based pricing, early warning | Predictive | P0 |

## 3. Detailed questions

### BQ01: Lending volume over time

**Question:** How did loan count and total approved amount change by fiscal year from FY2010 to FY2026, and which years are complete enough to compare?

**Decision:** Set growth targets, plan capacity, and judge whether a change in volume is real or a reporting artefact.

**Analysis:** Count loans and sum `GrossApproval` by `ApprovalFY`. Add year-over-year change, a three-year rolling average and the resolved share for each year.

**Fields:** `ApprovalFY`, `ApprovalDate`, `GrossApproval`, `LoanStatus`.

**Output:** A line chart for count and amount, plus a table with the resolved share and year-over-year change.

**Caveat:** The data contains approved loans only. Recent years include many unresolved loans, and FY2026 may be incomplete. Amounts are nominal USD and are not adjusted for inflation.

### BQ02: Industry mix and concentration

**Question:** Which industries account for the largest share of loan count and approved amount, and how concentrated is the portfolio?

**Decision:** Choose sectors to target, set concentration limits, and avoid relying on one industry.

**Analysis:** Group by two-digit and six-digit `NaicsCode`. Report count, approved amount, share of total, cumulative share and the top ten. Compare rankings by count and by amount. Add a concentration measure such as the Herfindahl-Hirschman Index if the segment count is manageable.

**Fields:** `NaicsCode`, `NaicsDescription`, `GrossApproval`.

**Output:** A Pareto chart or bar chart, plus a table of the top industries by count and by amount.

**Caveat:** NAICS codes may be missing, generic or inconsistent across years. A ranking by loan count can differ from a ranking by approved amount. The result describes SBA borrowers, not the startup's market.

### BQ03: Geography and regional risk

**Question:** Which states have the highest lending activity, and how do charge-off rates vary by state?

**Decision:** Decide where to expand, where to tighten credit, and whether regional concentration is acceptable.

**Analysis:** Group by `ProjectState`. Report loan count, approved amount, share of total and charge-off rate among resolved loans. Use a map or ranked bar chart. Show the number of resolved loans behind every rate.

**Fields:** `ProjectState`, `ProjectCounty`, `GrossApproval`, `LoanStatus`.

**Output:** A state-level table and map, with top and bottom states by activity and by charge-off rate.

**Caveat:** The data covers US states and territories, not the startup's market. Small states can show extreme rates from a handful of loans. The data has no `Region` field; map states to census regions only if that grouping is needed.

### BQ04: Charge-off rate

**Question:** What share of resolved loans is charged off, by count and by amount, and how does it vary by approval year?

**Decision:** Set loss expectations, judge portfolio health, and decide which vintage years need attention.

**Analysis:** Build the status funnel first: `PIF`, `CHGOFF`, `EXEMPT`, `COMMIT`, `CANCLD`. Then calculate the count-based rate `CHGOFF / (PIF + CHGOFF)` and the amount-based rate `SUM(GrossChargeOffAmount for CHGOFF) / SUM(GrossApproval for PIF + CHGOFF)`. Show the resolved share beside each rate.

**Fields:** `LoanStatus`, `GrossApproval`, `GrossChargeOffAmount`, `ApprovalFY`.

**Output:** KPI cards, a stacked status chart and a vintage line chart for the charge-off rate.

**Caveat:** `EXEMPT`, `COMMIT` and `CANCLD` are not successes or failures and must stay out of the outcome denominator. The data has no recovery amounts. Confirm whether `GrossChargeOffAmount` is principal only or includes interest and fees before comparing it with `GrossApproval`.

### BQ05: Characteristics associated with charge-off

**Question:** Which borrower and loan characteristics are associated with higher charge-off rates among resolved loans?

**Decision:** Adjust credit policy, target or avoid segments, set pricing and collateral rules, and decide where to investigate further.

**Analysis:** Compare charge-off rates across `BusinessAge`, `BusinessType`, NAICS group, term bands, initial-rate bands, guarantee share, `CollateralInd`, `RevolverStatus` and `JobsSupported`. Use counts, rates and confidence intervals. For categorical fields, use a chi-square test and an effect size such as Cramér's V. Keep a logistic regression for the modelling stage.

**Fields:** `LoanStatus`, `BusinessAge`, `BusinessType`, `NaicsCode`, `TermInMonths`, `InitialInterestRate`, `SBAGuaranteedApproval`, `GrossApproval`, `CollateralInd`, `RevolverStatus`, `JobsSupported`.

**Output:** A comparison table with `n`, rate and confidence interval for each segment, plus a heatmap or small-multiple chart.

**Caveat:** These are associations, not causes. Characteristics overlap, so a raw comparison can be confounded. Testing many segments raises the chance of a false positive; report how many tests were run and consider a correction. Small segments need a minimum-size rule.

### BQ06: Loan term and outcome

**Question:** Is scheduled loan term (`TermInMonths`) associated with loan outcome among resolved loans?

**Decision:** Set term limits and affordability rules, and decide whether longer terms need tighter credit criteria.

**Analysis:** State H0: no association between term and outcome. State H1: an association exists. If term is analysed in bands, use a chi-square test. If it is kept continuous, compare the term distribution for `PIF` and `CHGOFF` with a t-test or Mann-Whitney test, depending on normality and outliers. Report the test statistic, p-value or confidence interval, effect size and interpretation. Check assumptions.

**Fields:** `TermInMonths`, `LoanStatus`.

**Output:** A test table, a box or violin plot and a plain-language interpretation.

**Caveat:** `TermInMonths` is the scheduled term, not the realised loan duration. Realised duration can be computed from `ApprovalDate` to `PaidInFullDate` or `ChargeOffDate` for resolved loans, but it is an outcome, not an approval-time variable. Term is also correlated with loan size, loan type and borrower profile. A significant result does not show that changing the term changes the outcome.

### BQ07: Predicting charge-off

**Question:** Can information available at approval predict whether a loan will be charged off, and how well?

**Decision:** Prioritise applications for manual review, set risk-based pricing, and flag segments for early monitoring.

**Analysis:** Build a binary classifier on resolved loans: 1 = `CHGOFF`, 0 = `PIF`. Use approval-time features only. Split by time, not at random. Start with logistic regression, then compare tree-based models if they improve the results. Report the confusion matrix, precision, recall, F1, ROC-AUC, PR-AUC and calibration. Explain the main drivers.

**Fields:** Approval-time fields such as `GrossApproval`, `SBAGuaranteedApproval`, `TermInMonths`, `InitialInterestRate`, `BusinessType`, `BusinessAge`, `NaicsCode`, `ProjectState`, `ProcessingMethod`, `FixedorVariableInterestInd`, `RevolverStatus`, `CollateralInd` and `JobsSupported`.

**Exclude:** `LoanStatus`, `PaidInFullDate`, `ChargeOffDate`, `GrossChargeOffAmount`, `SoldSecMrktInd` and `AsOfDate`. Check `FirstDisbursementDate` for timing before using it.

**Output:** A model card, ROC and PR curves, a confusion matrix, calibration plot and feature importance.

**Caveat:** Charge-offs are the minority class, so accuracy alone is misleading. The model is for analytical decision support, not production scoring. It does not prove causation, and it is trained on a proxy dataset.

## 4. Validation rules

- The field exists in the actual CSV, not only in the dictionary.
- The field has enough non-missing values to support the analysis.
- Outcome questions use resolved loans only.
- Segment questions show `n` and flag small groups.
- Every question has a named output and a caveat.
- A question that cannot be answered is revised or dropped, with the reason recorded.

## 5. Questions to check before finalizing

- **BQ01:** Is FY2026 complete? What is the resolved share by year?
- **BQ02:** How many NAICS codes are missing or generic? Does the ranking change between count and amount?
- **BQ03:** Are all `ProjectState` values valid two-letter codes? How many resolved loans are behind each state rate?
- **BQ04:** Does `GrossChargeOffAmount` include interest and fees? Are there recoveries anywhere in the data?
- **BQ05:** Which characteristics have enough observations in each category? How many tests will be run?
- **BQ06:** Is `TermInMonths` continuous or clustered? Are there zero or negative terms?
- **BQ07:** How many resolved loans are available? What is the class balance? Which fields are truly available at approval?
