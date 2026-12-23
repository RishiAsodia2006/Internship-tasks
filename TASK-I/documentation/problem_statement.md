# Problem Statement

**Project:** End-to-End Business Intelligence Solution – FinTech  
**Organisation:** MaMo TechnoLabs  
**Author:** Rishi Asodia  
**Date:** 18 December 2026  
**Status:** Draft for mentor review  
**Related documents:** `business_understanding.md`, `business_questions.md`, `kpi_definitions.md`, `dataset_documentation.md`

## 1. Background

MaMo TechnoLabs has assigned an end-to-end business intelligence and predictive credit-risk project for a micro-lending startup. The startup lends small amounts to shop owners and small-business operators, and needs a data-driven view of lending performance, portfolio mix and credit risk. It has not provided its own loan records for the internship, so the project uses public SBA 7(a) loan extracts as a proxy. The two files cover FY2010–FY2026, carry 42 fields each and contain 949,395 raw rows; the 7(a) data dictionary defines the fields, including `LoanStatus` as the outcome.

## 2. The problem

Management has loan records but no agreed way to turn them into decisions. Today it cannot reliably answer:

- how much has been lent, and how that has changed over time;
- where the portfolio is concentrated by industry, state, business type and business age;
- what share of resolved loans are charged off, how large the charged-off balances are, and which segments carry them;
- which borrower and loan characteristics are associated with charge-off;
- whether information available at approval can rank loans by charge-off risk;
- which lending, pricing and monitoring decisions should change as a result.

The brief does not describe the current reporting process. The working assumption is that answers are assembled by hand and that definitions vary between reports. [TODO: confirm with mentor.] A charge-off rate based on loan count is not the same as one based on loan amount. Without fixed definitions, management cannot compare periods or segments with confidence.

The cost is not a single number I can calculate from this data. The risk is that capital goes to weak or over-concentrated segments, good segments are underserved, rates and terms are set without evidence, and there is no baseline for judging whether a lending policy works. [TODO: add startup loss figures if the mentor has them; otherwise keep this qualitative.]

**Problem statement:** Management cannot reliably measure lending performance, identify the borrower and loan characteristics associated with charge-off, or estimate charge-off risk at approval, because the loan data has not been consolidated into consistent metrics, tested against resolved outcomes, or used to build a validated risk model.

## 3. Analytical objectives

The brief sets five business objectives: Lending Performance Analysis, Portfolio Analysis, Credit Risk Analysis, Predictive Analytics and Management Decision Support. They translate into three kinds of analytical work.

### 3.1 Business intelligence

Build a consistent set of KPIs and a dashboard for loan counts, approved amounts, average loan amount, portfolio mix, geographic and industry patterns, loan outcomes and trends by fiscal year. Use one agreed definition per metric and show actual outcomes separately from model predictions.

The BI work is descriptive and diagnostic. It tells management what is in the portfolio and where the main differences are. It does not explain why a loan defaults.

### 3.2 Statistical analysis

Test at least one business question formally. The initial candidate is whether business age category is associated with loan outcome among resolved loans, using a chi-square test if its assumptions hold, or an alternative test if they do not. Other candidate tests will follow from the profiling results.

Each test will report the research question, H0 and H1, significance level, test choice and assumption checks, test statistic, p-value or confidence interval, effect size and business interpretation. A significant result is evidence of an association in this dataset, not proof that a characteristic causes charge-off.

### 3.3 Machine learning

Train a binary classifier on resolved loans: 1 = charged off, 0 = paid in full. Use only information available at approval. Exclude outcome and post-approval fields such as `LoanStatus`, `PaidInFullDate`, `ChargeOffDate` and `GrossChargeOffAmount`; check `FirstDisbursementDate` for timing before using it.

The split will be chronological, not random. The file names `train.csv` and `test.csv` will not be used as an ML split because they are fiscal-year slices. Start with logistic regression as a baseline, then compare tree-based models if they add value. Report the confusion matrix, precision, recall, F1, ROC-AUC, PR-AUC and calibration, and explain the main drivers.

The model is a decision-support tool for analysis. It is not a production credit-scoring system, an automated approval rule, or evidence that a feature causes charge-off.

### 3.4 Integration

The five objectives connect: Lending Performance, Portfolio and Credit Risk Analysis produce the descriptive and diagnostic findings; Predictive Analytics adds a risk estimate; Management Decision Support turns the results into segment-level actions with evidence and caveats. The Power BI dashboard, statistical results and model outputs should tell the same story with the same definitions.

## 4. Key business questions

The brief supplies seven initial questions. They are provisional and will be checked against the dictionary and the Day 4 profile.

| ID | Business question | Planned analysis | Caveat |
|---|---|---|---|
| BQ01 | How has the total approved loan amount changed over time? | Trend in `GrossApproval` and loan count by `ApprovalFY`; time-series summary | Approved amounts only; recent years include unresolved loans |
| BQ02 | Which industries receive the highest loan approvals? | Group by `NaicsCode` and `NaicsDescription`; compare count and approved amount | Missing or generic codes need a documented rule |
| BQ03 | Which geographic regions have the highest lending activity? | Group by `ProjectState` and `ProjectCounty`; compare count and approved amount | US states and territories only; not the startup's market |
| BQ04 | What proportion of resolved loans are charged off? | `CHGOFF / (PIF + CHGOFF)` by count and by amount; trend by approval year | Exclude `EXEMPT`, `COMMIT` and `CANCLD`; no recovered amounts |
| BQ05 | Which business and loan characteristics are associated with charge-off? | Compare outcome rates across business age, business type, industry, term, rate, guarantee share, collateral and other validated fields | Association only; multiple comparisons need care |
| BQ06 | Is loan duration associated with loan outcome? | Hypothesis test between `TermInMonths` and resolved outcome; test choice depends on coding and assumptions | Association, not causation; check term distribution first |
| BQ07 | Can approval-time information predict whether a loan will be charged off? | Binary classification on resolved loans with a time-based split; baseline and candidate models | Analytical model only; class imbalance; no production use |

BQ01–BQ03 are descriptive. BQ04 and BQ05 are diagnostic and feed the risk analysis. BQ06 is the likely formal statistical test, and BQ07 is the ML task. A question that cannot be answered with the available fields will be revised or dropped and the reason recorded in `business_questions.md`.

## 5. Constraints and assumptions

### Constraints

- The dataset is a proxy. It contains US SBA 7(a) loans, not the startup's own loans, and the startup's market, currency and typical loan size are not stated in the brief.
- The files have loan-level approval, paid-in-full and charge-off information, but no monthly balances, instalments, delinquency buckets, collection activity or recovery amounts.
- The data contains approved loans only. There are no denied applications, so approval rates and rejection reasons cannot be analysed.
- There are no borrower income, credit-bureau, demographic or financial-statement fields.
- `EXEMPT`, `COMMIT` and `CANCLD` are not resolved outcomes. They are excluded from charge-off rates and from the ML target population.
- `train.csv` and `test.csv` are fiscal-year slices (FY2020–FY2026 and FY2010–FY2019), not a valid ML train/test split.
- The dictionary has no `Loan_ID`. A usable identifier or row grain must be confirmed before SQL keys are designed.
- The files need duplicate and grain checks before counts are quoted.
- `JobsSupported` is self-reported by the lender and not audited.
- Raw data must not be uploaded to a public GitHub repository.
- The project is in Week 1. Later-week deliverables must not start before the Week 1 documentation and profiling are accepted.

### Assumptions

- The SBA 7(a) extracts are an acceptable proxy for demonstrating the method, subject to mentor approval and provenance confirmation. [TODO: confirm both.]
- `PIF` and `CHGOFF` accurately represent resolved outcomes, and the other status codes genuinely leave the outcome unresolved or out of scope.
- The approved-time fields used as model inputs are available when the credit decision is made. This must be checked field by field.
- `GrossApproval` is the approved loan amount, not a confirmed disbursed amount.
- The 7(a) data dictionary is the reference for field meanings, but it must be checked against the actual column names and values.
- Results are associations or predictions for this dataset, not causal effects.
- The model is for analytical decision support, not production scoring.
- No external data will be added unless the mentor approves it.

## 6. Expected business value

- One agreed set of KPI definitions, so management can compare periods and segments without conflicting numbers.
- A clear view of loan volume, approved amounts and portfolio concentration by industry, geography, business type and business age.
- Evidence on charge-off rates and charged-off balances among resolved loans, with unresolved and cancelled loans kept out of the denominator.
- A tested answer to at least one business question, reported with its uncertainty and without a causal claim.
- A baseline risk model that shows whether approval-time information can rank loans by charge-off risk, with its limits stated.
- A dashboard and reproducible analysis that management can use as a starting point for discussion and as a template for re-running on the startup's own data.
- A documented assessment of what the proxy data cannot answer, so the startup knows which additional records it would need.

The project does not produce a startup-specific loss forecast, a monthly collections view, a causal estimate of a lending policy, or a production credit score. Those require the startup's own loan-level records and a separate validation.

The immediate next step is to validate the business questions and assumptions against the data dictionary and the Day 4 profile. Questions that cannot be answered with the available fields will be revised or dropped before the KPI definitions are fixed.

## Open items

- Confirm the provenance of the two CSV files and mentor approval for the proxy dataset. [TODO]
- Confirm the startup's market, currency and typical loan size if known. [TODO]
- Confirm the current reporting process described in section 2. [TODO]
- Verify the data grain, duplicate rule and a usable loan identifier. [TODO]
- Confirm whether FY2026 is complete in the extract. [TODO]
