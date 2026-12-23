# Business Understanding

**Project:** End-to-End Business Intelligence Solution – FinTech  
**Organisation:** MaMo TechnoLabs  
**Author:** Rishi Asodia  
**Date:** 18 December 2026  
**Status:** Draft for mentor review  
**Related documents:** `problem_statement.md`, `business_questions.md`, `kpi_definitions.md`, `dataset_documentation.md`

## 1. Business context

The project concerns a micro-lending startup that gives small loans to shop owners and small-business operators. The brief does not state the startup's country, currency, typical loan size, interest rate or loan terms, so this document does not assume them. [TODO: confirm with mentor if these details exist.]

A lender of this kind earns interest and fees on the loans it keeps on its books. It loses money when a borrower stops repaying and the loan is charged off. It also pays to find borrowers, assess applications, disburse loans and collect payments. Capital is finite, so money lent to a weak borrower is money that cannot be lent to a stronger one.

The largest risk is that a borrower does not repay. A second risk is concentration: too much lending to one industry, one location or one type of business. The startup also has less information about a small shop owner than a bank has about a large company, because small borrowers often do not have audited accounts or long credit histories.

The brief does not provide the startup's own loan records. This project therefore uses public SBA 7(a) loan data as a proxy. Section 6 explains what that changes. The project builds a business intelligence, statistical and machine-learning solution for this setting, using the SBA extracts as the working dataset.

## 2. Stakeholders and the decisions they need to make

The roles below are inferred from the brief. [TODO: confirm with mentor.] The project supports their decisions; it does not make them.

| Stakeholder | Decision | Information needed |
|---|---|---|
| Management / founders | Where to grow, which customer segments to focus on, how to divide capital | Loan volume and amount by year; mix by industry, state and business profile; charge-off trends; concentration |
| Credit / risk team | Approve or decline an application; set loan size, term, rate and collateral requirements | Charge-off rates by segment; characteristics linked to charge-off; a risk estimate for each application |
| Lending / operations | Which industries and areas to target; how to change the lending process | Geographic and industry patterns; business type and age patterns; differences by loan product |
| Portfolio monitoring / collections | Which segments and loan vintages to watch | Charge-off trends by approval year and segment; charged-off amounts. Monthly delinquency and collection data are not in this dataset |
| Finance / reporting | What loss level to expect; how to report it | Agreed KPI definitions; count-based and amount-based rates; clear exclusion rules |
| Mentor / reviewer | Accept the work against the brief | Documentation, reproducible analysis, warehouse design, dashboard and model evaluation |

The dashboard and model are decision-support tools. A predicted risk score is one input to a credit decision, not a replacement for it.

## 3. Core problem

Management has loan records but no consistent way to turn them into answers. Today it cannot reliably answer:

- how much has been lent, and how that has changed over time;
- where the portfolio is concentrated by industry, state, business type and business age;
- what share of resolved loans are charged off, how large the charged-off balances are, and which segments carry them;
- which borrower and loan characteristics are associated with charge-off;
- whether information available at approval can rank loans by charge-off risk;
- which lending, pricing and monitoring decisions should change as a result.

The brief does not describe the current reporting process. The working assumption is that answers are assembled manually and that definitions vary between reports. [TODO: confirm with mentor.] A charge-off rate based on loan count is not the same as one based on loan amount. Without fixed definitions, management cannot compare periods or segments with confidence.

The cost is not a single number I can calculate from this data. The risk is that capital goes to weak or over-concentrated segments, good segments are underserved, rates and terms are set without evidence, and there is no baseline for judging whether a lending policy works. [TODO: if the mentor has startup loss figures, add them; otherwise keep this qualitative.]

**Problem statement:** Management cannot reliably measure lending performance or identify the borrower and loan characteristics associated with charge-off, because loan records are not consolidated into consistent metrics, tested against outcomes, or used to estimate risk at approval.

## 4. Project objectives

The brief defines five objectives. Each one maps to a part of the analysis.

### Objective 1: Lending Performance Analysis

Measure loan counts, total approved amount, average loan amount, term distribution and trends by fiscal year. Main fields: `GrossApproval`, `ApprovalFY`, `ApprovalDate`, `TermInMonths`.

Limit: the extract contains approved loans only. It has no rejected applications, so this is not an approval-rate analysis. `GrossApproval` is the approved loan amount, not a confirmed disbursement. Recent approval years contain many loans that have not resolved.

### Objective 2: Portfolio Analysis

Describe the mix of lending by industry, state, business type, business age and loan characteristics. Main fields: `NaicsCode`, `NaicsDescription`, `ProjectState`, `BusinessType`, `BusinessAge`, `InitialInterestRate`, `FixedorVariableInterestInd`, `SBAGuaranteedApproval`, `ProcessingMethod`, `CollateralInd`, `RevolverStatus`.

Limit: industry codes and categories need validation during profiling. A ranking by loan count can differ from a ranking by approved amount. Missing codes will be documented, not filled with guesses.

### Objective 3: Credit Risk Analysis

Measure charge-off frequency, charged-off amounts, charge-off rates and trends by approval year, and compare rates across segments. Main fields: `LoanStatus`, `ChargeOffDate`, `GrossChargeOffAmount`, `PaidInFullDate`.

Only `PIF` and `CHGOFF` are resolved outcomes. Rates use `CHGOFF / (PIF + CHGOFF)`. `EXEMPT` loans are open or unresolved, `COMMIT` loans are undisbursed, and `CANCLD` loans were cancelled; none of these is treated as a success or a failure. `GrossChargeOffAmount` is the total balance charged off, including the guaranteed and non-guaranteed portions. It does not include later recoveries because the data has no recovery field.

This objective also includes at least one formal statistical test, for example whether business age is associated with loan outcome, with the assumptions checked and the result reported as an association, not a cause.

### Objective 4: Predictive Analytics

Build a binary classifier for resolved loans: 1 = charged off, 0 = paid in full. Use only information available at approval. Candidate inputs include loan amount, SBA guarantee amount, initial rate, term, business type, business age, NAICS code, state, processing method, fixed/variable indicator, revolver status, collateral indicator and jobs supported. `JobsSupported` is self-reported by the lender and not audited, so treat it with caution.

Exclude fields that become available after approval or after the outcome: `LoanStatus`, `PaidInFullDate`, `ChargeOffDate`, `GrossChargeOffAmount`, `SoldSecMrktInd` and `AsOfDate`. Check `FirstDisbursementDate` before using it.

Start with logistic regression as a baseline, then compare tree-based models if they add value. Split by time rather than at random, and report the confusion matrix, precision, recall, F1, ROC-AUC, PR-AUC and calibration. Explain the main drivers.

The model estimates risk for analytical use. It is not a production credit-scoring system, and it does not prove that any feature causes charge-off.

### Objective 5: Management Decision Support

Combine the dashboard, statistical findings and model outputs into segment-level findings and recommendations. Each recommendation should name the segment, the action, the evidence behind it and the caveat.

The five objectives fit together: 1 to 3 describe and diagnose the portfolio, 4 estimates risk, and 5 turns the results into decisions.

## 5. Scope

**In scope**

- The two SBA 7(a) extracts in `data/raw/` (FY2010–FY2019 and FY2020–FY2026, 42 fields each) and the 7(a) data dictionary.
- Week 1 documentation and profiling: business understanding, problem statement, business questions, KPI definitions, dataset documentation and initial data inspection.
- Later weeks: cleaning, EDA, statistical tests, feature engineering, machine learning, PostgreSQL staging and star schema, analytical SQL, Power BI dashboard, recommendations and final documentation.
- The stack in the brief: Python, pandas, NumPy, SciPy, scikit-learn, PostgreSQL, SQL, Power BI, Jupyter and Git.

**Out of scope**

- The 504 loan programme.
- Monthly repayment, instalment, delinquency, collection and recovery analysis. These fields do not exist in the data.
- Rejected applications, approval rates and rejection reasons.
- Borrower income, credit-bureau data, demographics or financial statements.
- Causal claims about lending policy, real-time scoring, automated approvals or production deployment.
- External datasets unless the mentor approves them.
- Treating `train.csv` and `test.csv` as a machine-learning train/test split.

The outcome analysis covers resolved SBA 7(a) loans. The prediction point is loan approval, using only information available then.

## 6. The proxy-dataset limitation

The SBA data is not the startup's data. The differences matter for how results are read.

| Dimension | Startup scenario | SBA 7(a) proxy | Effect on interpretation |
|---|---|---|---|
| Lender and risk sharing | Startup lends its own capital and keeps the credit risk | US banks and credit unions originate 7(a) loans; SBA guarantees part of the loan (`SBAGuaranteedApproval`) | Underwriting incentives and loss given default differ; the guarantee is not the startup's exposure |
| Product, size and term | Small loans to shop owners; the brief does not give amounts, rates or terms | 7(a) term loans and lines of credit, often larger and longer, with lender-specific pricing and collateral | Absolute amounts, rates, terms and charge-off patterns do not transfer one-to-one |
| Market and currency | Startup's market and currency are not stated in the brief | US states and territories, US dollars | Geographic findings describe US state patterns, not the startup's catchment |
| Time window | Startup history is not available | FY2010–FY2026, including post-2008 recovery, rate changes and COVID-era programmes | Trends reflect US lending conditions and policy, not the startup's lifecycle |
| Repayment detail | A lender would normally have instalment and collection records | Loan-level snapshot (`AsOfDate`); approval, paid-in-full and charge-off dates, but no monthly balances, payments or arrears | Monthly collection efficiency, delinquency buckets and recovery rates cannot be computed |
| Outcomes | Loans eventually repay or fail | `PIF` and `CHGOFF` are resolved; `EXEMPT` is open or unresolved; `COMMIT` is undisbursed; `CANCLD` is cancelled | Rates use resolved loans only; unresolved loans are censored, not successes or failures |
| Selection | Startup's applicants and borrowers | SBA-guaranteed approved loans only; no denied applications or borrower financials | Approval rates, rejection reasons and borrower affordability cannot be studied |
| Data quality | Startup systems unknown | 42 fields; no `Loan_ID` in the dictionary; duplicate rows need checking; `JobsSupported` is self-reported and not audited; file names are fiscal-year slices | Verify grain and duplicates before quoting counts; do not split by file name |

The raw files contain 949,395 rows across the two extracts. `PIF` and `CHGOFF` together account for 515,077 rows, a raw charge-off rate of 8.30% by count. In the FY2020–FY2026 file, 61.1% of rows are `EXEMPT`, so that period is heavily censored. These are raw counts before de-duplication and will be re-checked in `01_data_understanding.ipynb`.

The proxy still supports the project's method. Both settings are small-business lending, and the SBA files have loan amount, industry, location, business characteristics and eventual outcome. They are enough to demonstrate the BI, statistical and ML workflow and to generate hypotheses about segment risk. They are not enough to claim what the startup's charge-off rate will be. Findings must be re-tested on the startup's own portfolio before they become lending policy.

## 7. Success criteria

| Area | Criterion | Evidence |
|---|---|---|
| Business understanding | All sections complete; open assumptions listed; mentor review recorded | This document and review notes |
| Data readiness | Both extracts profiled; grain, duplicates, data types, missing values, date ranges and status mix documented; schema checked against the dictionary | `01_data_understanding.ipynb`, `dataset_documentation.md` |
| KPI integrity | Every KPI has a formula, grain, denominator and exclusion rule; count-based and amount-based rates are separate; unresolved loans excluded from outcome rates | `kpi_definitions.md`, SQL and notebook outputs |
| BI | Dashboard answers the business questions with consistent definitions; actual outcomes and model predictions are shown separately; accessible link | Power BI dashboard |
| Statistics | At least one test with H0 and H1, significance level, assumption checks, test statistic, p-value or confidence interval, effect size and business interpretation; no causal claim | Statistical notebook |
| Machine learning | Time-based split; baseline plus candidate models; confusion matrix, precision, recall, F1, ROC-AUC, PR-AUC and calibration; leakage audit; explainability; limitations stated | ML notebook and model documentation |
| Decision support | Each recommendation names the segment, action, evidence and caveat | Insight report and presentation |
| Delivery | Repo structure, README, requirements, commit history; raw data not on public GitHub; Week 1 complete before Week 2 | GitHub repository |
| Timeline | Final submission by 18 January 2027 | Week 5 checklist |

I will not set a target AUC or accuracy before seeing the data. The model will be judged against a baseline and against whether its outputs are useful and honestly reported.

## Open items

- Confirm the provenance of the two CSV files and record mentor approval for the proxy dataset. [TODO]
- Confirm the startup's market, currency and typical loan size if the mentor has them. [TODO]
- Verify the data grain and the duplicate rule. [TODO]
- Confirm whether FY2026 is complete in the extract. [TODO]
- Identify a usable loan identifier, since the dictionary has no `Loan_ID`. [TODO]
