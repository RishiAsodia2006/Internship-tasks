# Model card: Charge-off logistic baseline

**Author:** Rishi Asodia  
**Date:** 23 December 2026  
**Status:** Supplementary analysis, not required by the portal brief  
**Notebook:** `models/model.ipynb`  
**Dashboard results:** `src/export_model_results.py` writes the files in `models/results/`

## Purpose

Estimate the probability that a resolved SBA 7(a) loan ends in charge-off, using only information available at approval. This is a baseline added as extra practice. The portal brief asks for a statistical test, not a classifier, and the Predictive Analytics page in `FinTech_BI.pbix` shows the test results of this model.

## Target and population

- Population: resolved loans only, where `LoanStatus` is `PIF` or `CHGOFF`.
- Target: `0` = `PIF`, `1` = `CHGOFF`.
- `EXEMPT`, `COMMIT` and `CANCLD` are excluded because their final outcome is unknown.
- FY2020–FY2026 are excluded from modelling because most loans are `EXEMPT` and unresolved.

## Split

| Set | ApprovalFY | Rows | Charge-off rate |
|---|---|---:|---:|
| Train | 2010–2017 | 356,637 | 7.56% |
| Test | 2018–2019 | 75,345 | 10.10% |

The split is chronological. Random splitting would let later information leak into training.

## Features

44 features total.

Numeric (5): `GrossApproval`, `SBAGuaranteedApproval`, `InitialInterestRate`, `TermInMonths`, `JobsSupported`. Missing numeric values are filled with the training median.

Categorical (5, one-hot encoded): `BusinessType`, `BusinessAge`, `FixedorVariableInterestInd`, `ProcessingMethod`, `CollateralInd`. Missing categories become `"Unknown"`. Test columns are aligned to the training columns, with missing dummy columns set to 0.

Excluded: `LoanStatus`, `PaidInFullDate`, `ChargeOffDate`, `GrossChargeOffAmount`, borrower name and address fields, and all other fields not available at approval.

## Model

`LogisticRegression(max_iter=1000, class_weight="balanced")`, fitted on the 44 features above. `class_weight="balanced"` compensates for the minority charge-off class.

The fitted model is not saved to a file. Running the notebook trains it again.

## Metrics on the test set

| Metric | Value |
|---|---:|
| Confusion matrix | `[[42852, 24883], [1079, 6531]]` |
| Precision (charge-off) | 0.208 |
| Recall (charge-off) | 0.858 |
| F1 (charge-off) | 0.335 |
| ROC-AUC | 0.843 |
| ROC-AUC without `TermInMonths` | 0.686 |

Reading the confusion matrix: rows are actual `PIF`, `CHGOFF`; columns are predicted `PIF`, `CHGOFF`. The test set has 7,610 charge-offs. The model flags 31,414 loans as charge-off, of which 6,531 are true charge-offs and 24,883 are false alarms. It misses 1,079 charge-offs.

Recall is high because the balanced class weight favours catching charge-offs. Precision is low, so most flagged loans are not charged off. Accuracy is not reported because it is misleading at this class balance.

## Limitations

- Trained on US SBA 7(a) guaranteed loans as a proxy for a micro-lending startup; not the startup's own portfolio.
- The model relies mostly on `TermInMonths`, which may have been changed after charge-off. Among resolved FY2010–FY2019 loans, 86.4% of `PIF` loans have a term in whole years, against 10.9% of `CHGOFF` loans. If so, the model sees part of the answer, and 0.686 is the safer ROC-AUC estimate.
- Chronological drift is not tested beyond the FY2018–FY2019 holdout.
- No calibration check, threshold tuning, cross-validation or stronger model comparison was done.
- The model shows association, not causation. It is not production-ready and must not be used to approve or reject real loan applications.

## How to rerun

Open `models/model.ipynb` with the Jupyter working directory set to `TASK-I/models`, then run all cells. The notebook reads `../data/processed/loans_clean.csv`. To update the dashboard page, run `python src/export_model_results.py` from `TASK-I`, then refresh Power BI. The required statistical test is in `notebook/statistical_test.ipynb`.
