# Healthcare Pricing Experiment Analysis — RAND HIE

## Problem statement

The internship task is to analyse a randomised health insurance experiment (RAND HIE, United States, 1974–1982) and turn the findings into a pricing-relevant story for a multi-specialty clinic chain in Ahmedabad.

**What we knew going in:**
- RAND HIE assigned families to insurance plans with different cost-sharing rates: 0%, 25%, 50%, 95%, 100% coinsurance, with an individual deductible on some plans.
- The dataset has 20,190 person-years across 5,912 people and five study years.
- The job required: an experiment-design check, statistical significance, a revenue-impact estimate, and at least one cohort or retention analysis — plus a model, its evaluation, and recommendations.

**Important caveat:** RAND HIE varied how much of a medical bill an insured person paid. It did not vary clinic consultation fees, and it ran in 1970s America. Nothing here is an observed Ahmedabad clinic result. Everything about Ahmedabad is a labelled scenario built on stated assumptions.

## Solution

Notebooks 00–09, executed in order:

| Notebook | What it does |
|---|---|
| `00_Project_Setup.ipynb` | Paths, environment versions, random seed, raw-file shape check |
| `01_Data_Understanding.ipynb` | Profile raw data, panel structure, arms, missingness, outcome distributions |
| `02_Data_Cleaning_EDA.ipynb` | Cleaning decisions, validation checks, EDA, saved cleaned data |
| `03_Experiment_Design.ipynb` | Six arm definitions, covariate balance, site-by-arm entanglement, design limits |
| `04_Statistical_Analysis.ipynb` | Kruskal–Wallis tests, pairwise comparisons, four adjusted models, sensitivity checks |
| `05_Cohort_Retention_Analysis.ipynb` | Person-level retention patterns by year and arm |
| `06_Feature_Engineering.ipynb` | Modelling table (20,186 rows × 21 cols), leakage exclusions, correlation check |
| `07_Predictive_Modeling.ipynb` | Baseline, Ridge, two-part logistic × ridge, Random Forest; grouped train/test split |
| `08_Model_Evaluation.ipynb` | Grouped 5-fold CV, calibration, error by arm and spending band, coefficient inspection |
| `09_Revenue_Impact_Analysis.ipynb` | Illustrative revenue scenarios from visit effects, with breakeven fee uplift |

**Key decision:** All code lives in notebooks (no `src/` folder). `data/raw` is never edited; cleaned and model-ready files go to `data/processed`; figures, tables, metrics, predictions go to `outputs/`; models go to `model/`.

## Methodology used

**Arms.** Six groups built from `coins` and `idp`: free care (plan 11), 0% + deductible, 25%, 50%, 95%, 100% + deductible. Free care is the reference arm.

**Data preparation.** Dropped non-variable columns (`rownames`, `ghindx` kept as imputed `xghindx`, `lnum` duplicate of `lfam`). Built `log1p_meddol` for skewed spending; `lnmeddol` missing wherever spending is zero is structural, not imputed. Model frame drops 4 rows missing `educdec`: 20,186 person-years, 5,908 people.

**Statistical analysis.** Person-level collapse (one row per person) for Kruskal–Wallis tests so repeated years do not inflate evidence. Adjusted models control for age, sex, race, income, education, family size, health index, disease score, physical limitations, health self-ratings, baseline physical, and site — with standard errors clustered by `zper`. OLS on `log1p(meddol)`, binomial GLM for any spending, OLS on log spending among spenders, Poisson for physician visits. Sensitivity checks: without site, excluding the small single-site arm, year 1 only.

**Evaluation.** Grouped split by `zper` (train 16,107 rows / 4,726 people; test 4,079 rows / 1,182 people) so no person appears on both sides. GroupKFold 5-fold cross-validation. Metrics: MAE, RMSE, R², RMSE on log scale for spending; AUC, accuracy, Brier score for any spending. Two-part model (probability of spending × amount among spenders).

**Revenue scenario.** Illustrative: 10,000 visits/year at ₹600/visit = ₹60 lakh free-care base. Applied Poisson visit incidence-rate ratios from the adjusted model. Spending-lens changes shown alongside as a secondary view.

## Conclusion

**Cost sharing reduces use on two margins.** Against free care, every cost-sharing arm has lower odds of any spending (odds ratios 0.28–0.53), lower spending among spenders (−21.7% to −38.5%), and fewer physician visits (IRR 0.77 down to 0.58, i.e., 23% to 42% fewer visits). All adjusted effects are below free care with p < 0.001.

**The pattern is not a clean dose-response.** The 50% arm’s unadjusted mean matches free care, but its median and adjusted estimate do not — a few large spenders lift the mean. The mildest visit drop is at 25% cost sharing; the steepest is at 100% + deductible, which is also small (286 people), single-site, and imbalanced.

**Predictive signal is modest.** The any-spending classifier reaches AUC ~0.73 (useful for ranking/targeting, weak for individual calls). Dollar predictions are poor: R² around zero or negative on holdout. Models shrink toward the mean — above-$1,000 spenders average $2,180 actual vs $74–$101 predicted.

**Revenue scenario (illustrative only).** With fees held constant, cost sharing cuts revenue roughly 23% (25% arm) to 42% (100% + deductible arm). Breakeven fee uplift to hold revenue flat: about +30% to +72%, before any further demand response to the higher fee itself.

**For Ahmedabad:** run a modest, monitored pilot with chronic-care exemptions and a clear revenue-and-access dashboard. Do not copy the RAND arms directly — they are 1970s US insurance parameters, not clinic fees. The numbers here are evidence of direction, not a prescription.

## Files

- `notebooks/00–09.ipynb` — analysis notebooks in order
- `data/raw/RandHIE.csv` — raw data, read-only
- `data/processed/` — cleaned and model-ready CSVs
- `outputs/` — figures, tables, metrics, predictions
- `model/` — fitted model artefacts (joblib)
- `documentation/` — per-notebook method notes plus Limitations.md and Business_Recommendations.md

## Reproducibility

- Seed 42; library versions saved in `outputs/metrics/environment_versions.csv`.
- Notebooks run top to bottom in order; each reads the previous stage’s saved output.
- Human-audited documentation with no AI-filler phrases (checked with the human audit script).
- One known issue: `outputs/figures/classification_calibration_08.png` is blank — re-run cell 8 and cell 13 of `08_Model_Evaluation.ipynb` with `savefig` before `plt.show()`.
