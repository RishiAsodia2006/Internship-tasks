# End-to-End Business Intelligence Solution – FinTech

## Problem Statement

A micro-lending startup gives small loans to shop owners and small businesses. It has loan records but no agreed way to turn them into decisions about growth, portfolio mix and credit risk.
The objective of this project is to build a complete Business Intelligence solution: raw data → cleaned warehouse tables → KPI dashboards → insight report.
The startup has not shared its own loan records, so the project uses public US SBA 7(a) loan data (FY2010–FY2026) as a proxy.

## Solution

Python cleans the data, PostgreSQL stores it in a star schema, and Power BI shows the results.
The project follows these weekly milestones:
1. **Week 1 – Business Questions and KPI Definitions:** Define the [business questions](documentation/business_questions.md) and agree one formula for each [KPI](documentation/kpi_definitions.md).
2. **Week 2 – Data Collection and Cleaning:** Combine two SBA extracts, fix status values and dates, and remove duplicate records with Python.
3. **Week 3 – Star Schema and SQL:** Load the clean data into PostgreSQL and build dimension tables, a fact table and KPI views.
4. **Week 4 – Interactive Dashboard:** Build a five-page Power BI report on top of the KPI views.
5. **Week 5 – Insight Report and Presentation:** Answer the business questions, support a claim with a statistical test, and give recommendations. The [management presentation](reports/management_presentation.md) gives a one-page overview and conclusion.

## Deliverables

### 1. Reproducible Cleaning Notebook

[`notebook/data_cleaning.ipynb`](notebook/data_cleaning.ipynb) reads the two raw files and writes one clean file. Every change is recorded in the [data cleaning log](documentation/data_cleaning_log.md).

| Step | Rows |
|---|---:|
| Raw records | 949,395 |
| Exact duplicates removed | 1,532 |
| Clean records | 947,863 |

### 2. SQL Model with Documentation

The [`sql/`](sql/) folder has the scripts that build the database, in number order. `02_load.sql` is not stored in Git because it holds a personal file path; the [setup guide](documentation/how_to_setup.md) has its full code. The design is explained in [star_schema.md](documentation/star_schema.md).
- **Fact table:** `fact_loan`, with one row per loan.
- **Dimensions:** date, business, location, lender and program.
- **KPI views:** eight views; the dashboard reads seven of them.
- **Quality checks:** 15 checks that compare the loaded data with the clean file.

### 3. Dashboard

The dashboard file is [`dashboard/FinTech_BI.pbix`](dashboard/FinTech_BI.pbix).

| Page | What it shows |
|---|---|
| Executive Overview | Main KPIs, approved amount and charge-off rate by year |
| Lending Analysis | Largest sectors and states, with industry details |
| Loan Performance | Paid-in-full and charged-off loans by approval year |
| Credit Risk | Charge-off rate by business age, business type, loan term and state |
| Predictive Analytics | Results of the charge-off model on test loans |

**Does it open automatically? No.** Download the file and open it yourself in Power BI Desktop. It opens with the results of this project. To show other data, follow the [setup guide](documentation/how_to_setup.md).

The dashboard is shared as a file and is not published online.

### 4. Insight Report with Recommendations

The full report is [reports/insight_report.md](reports/insight_report.md). Outcome rates use only resolved loans, which are loans that were paid in full or charged off.

| KPI | Value |
|---|---:|
| Total loans | 947,863 |
| Total approved amount | $418.4bn |
| Resolved loans | 514,742 |
| Charge-off rate by count | 8.31% |
| Charge-off rate by amount | 3.39% |

Main findings:
- **Lending Growth:** Approved amount rose from $12.34bn in FY2010 to $37.28bn in FY2025.
- **Industry:** Hotels and motels received the most money ($31.20bn) and had a low charge-off rate (2.58%). Full-service restaurants had a rate of 10.14%.
- **Location:** California received the most money ($63.26bn). Florida had the highest charge-off rate (13.06%) among states with at least 1,000 resolved loans.
- **Business Age:** Businesses up to 2 years old had a charge-off rate of 14.72%, compared with 6.28% for businesses of 5 or more years.
- **Loan Term:** Loans under 36 months had a rate of 41.68%, compared with 2.00% for loans of 120 months or more. Some terms may have been changed after charge-off, so this gap needs checking.

Recommendations:
1. **Review Risky Segments:** Look more closely at young businesses and loans under 60 months. Do not reject them automatically.
2. **Fix Missing Data:** Record business age for every loan. Loans with unknown age had a charge-off rate of 43.51%.
3. **Monitor Recent Years:** Track FY2022–FY2024 separately, because many of these loans have no final outcome yet.
4. **Report Both Rates:** Show the charge-off rate by count and by amount together.
5. **Resolve Data Issues:** Correct the known date and field problems before using the data in daily work.

### 5. Statistical Test (Special Constraint)

**Claim:** Charge-off rate is related to business age.

| Item | Result |
|---|---:|
| Test | Chi-square test of independence |
| Loans tested | 472,225 |
| Chi-square (df = 8) | 2,287.53 |
| p-value | < 0.001 |
| Effect size (Cramér's V) | 0.070 |

New businesses had a charge-off rate 8.64 percentage points higher than businesses that changed ownership (95% confidence interval: 7.94 to 9.34).
The relationship is real but small, and it does not prove that business age causes charge-off. The test is in [`notebook/statistical_test.ipynb`](notebook/statistical_test.ipynb).

### 6. Charge-off Model (Extra Work)

A Logistic Regression model was added as extra practice. The brief does not ask for it. It was trained on FY2010–FY2017 loans and tested on 75,345 loans from FY2018–FY2019.

| Metric | Score |
|---|---:|
| ROC-AUC | 0.843 |
| ROC-AUC without loan term | 0.686 |
| Recall | 85.8% |
| Precision | 20.8% |
| F1-score | 33.5% |

The model depends heavily on loan term, which may have been changed after charge-off. The score without loan term is the safer estimate.

## What to Submit

| Required | Where it is |
|---|---|
| Repository and notebooks | This repository: [`notebook/`](notebook/), [`sql/`](sql/), [`models/`](models/) and [`src/`](src/) |
| Dashboard link | [`dashboard/FinTech_BI.pbix`](dashboard/FinTech_BI.pbix) |
| Final report | [`reports/insight_report.md`](reports/insight_report.md) |
| Management presentation | [`reports/management_presentation.md`](reports/management_presentation.md) |

## How to Run

The [setup guide](documentation/how_to_setup.md) explains who can use this project, what data is needed, where to place it, and how to connect PostgreSQL and Power BI.
The loan CSV files are not in this repository because they contain borrower names and addresses.

## Conclusion

The project turns raw loan records into clean tables, consistent KPIs and a dashboard that management can use to follow lending and credit risk.
Around 8 in 100 resolved loans were charged off, and the rate differs clearly by industry, state and business age. These differences can guide which loans need a closer review.
The data describes US SBA loans and not the startup's own customers, and recent years are incomplete. The results should be checked against the startup's own loans before they are used for real lending decisions.

## Technologies Used

- Python
- Pandas
- NumPy
- Matplotlib
- Seaborn
- SciPy
- Scikit-learn
- Jupyter Notebook
- PostgreSQL
- Power BI
