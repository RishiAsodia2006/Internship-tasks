# Project methodology

## The assignment

The internship task is a pricing experiment analysis for a multi-specialty clinic chain in Ahmedabad. It asks for three things: build a predictive or analytical model, validate it and explain its limits, and turn the result into business recommendations. The mandatory deliverables are an experiment design check, statistical significance, a revenue impact estimate, and at least one cohort or retention analysis. The final submission is a Jupyter notebook link, a model evaluation, and a recommendations presentation.

## The data we use, and what it is not

The dataset is the RAND Health Insurance Experiment (RAND HIE), a randomised insurance study run in the United States from 1974 to 1982. `data/raw/RandHIE.csv` holds 20,190 person-years for 5,912 people across five study years. Families were assigned to plans with different coinsurance rates (0, 25, 50, 95, 100 percent) and, for some plans, an individual deductible.

This is not a pricing trial at an Ahmedabad clinic. RAND HIE varied how much of a medical bill an insured person paid; it did not vary the fee a clinic sets for a consultation. So the project keeps two things apart:

- What the data shows about cost-sharing, spending and utilisation is reported as a finding from RAND HIE, with its own caveats.
- Any Ahmedabad pricing scenario is a translation built on stated assumptions. It is labelled as a scenario, never presented as an observed experimental result.

The full variable list is in `Data_Dictionary.md`, and the structure of the file is described in `Dataset_Documentation.md`.

## How the project is organised

The project is notebook-centric. There is no `src/` folder and no package to import. Notebooks run in order, each one builds on the data saved by the one before it, and the outputs sit in known folders.

| Notebook | Job | Status |
|---|---|---|
| `00_Project_Setup.ipynb` | Imports, version record, paths, shared settings, shape check | Done |
| `01_Data_Understanding.ipynb` | Profile the raw file, panel structure, arms, missingness, outcome distributions | Done |
| `02_Data_Cleaning_EDA.ipynb` | Cleaning decisions, checks, EDA on the cleaned frame | Done |
| `03_Experiment_Design.ipynb` | Arm definition, covariate balance, sample restrictions, design limits | Done |
| `04_Statistical_Analysis.ipynb` | Hypothesis tests, confidence intervals, effect sizes, adjusted models | Done |
| `05_Cohort_Retention_Analysis.ipynb` | Cohorts and follow-up, given the panel structure | Done |
| `06_Feature_Engineering.ipynb` | Build the modelling table, handle collinearity and transforms | Done |
| `07_Predictive_Modeling.ipynb` | Fit models with a stated business reason | Done |
| `08_Model_Evaluation.ipynb` | Split, cross-validate, compare against baselines | Done |
| `09_Revenue_Impact_Analysis.ipynb` | Scenario estimates, clearly separated from observed spending | Done |

Data moves in one direction: `data/raw` is read-only, working files go to `data/interim`, and the analysis-ready file goes to `data/processed`. Figures, tables, metrics and predictions are written to `outputs/`. Fitted models, when there are any, go to the existing `model/` folder. Documentation stays in `documentation/`.

## Notebooks 00 and 01

Notebook 00 sets the project root from the working directory, defines all paths, creates the missing output folders, sets a random seed, prints library versions and saves them to `outputs/metrics/environment_versions.csv`. It then reads the raw file and confirms the expected 20,190 rows and 46 columns. It does not change the raw data.

Notebook 01 looks at the file without editing it. The main points it establishes:

- One row is one person-year. `zper` identifies a person (5,912 people). People appear between 1 and 5 times, with a mean of 3.42 rows. Most have either 3 or 5 rows, which explains why study years 4 and 5 have roughly 1,700 rows against about 5,500 for years 1 to 3.
- The 18 plan codes map cleanly onto five coinsurance values plus the individual-deductible flag. Plan, coinsurance, site and deductible status never change within a person.
- Spending is heavily right-skewed: `meddol` has mean 171.57, median 35.38, maximum 39,182.02, and 22.06% of rows are zero.
- Missing values sit in a few columns only: `ghindx` (5,223), `lnmeddol` (4,453, exactly where spending is zero), `mdeoff` and `pioff` (5 each), and `educdec` (4).

## Cleaning decisions in notebook 02

These are the choices made so far in `02_Data_Cleaning_EDA.ipynb`:

- Dropped `rownames`. It is a 1 to 20,190 row index from R, not a measured variable.
- Dropped `ghindx` and kept `xghindx`. The latter has no missing values and equals `ghindx` wherever `ghindx` is observed, so it is the source's imputed health index.
- Kept `lnmeddol` as supplied and added `log1p_meddol = log1p(meddol)`. The 4,453 missing `lnmeddol` values are structural (log of zero), so they were not imputed.
- Kept the rows with missing `educdec`, `mdeoff` or `pioff`. There are at most 5 such rows; the cleaned file keeps them and modelling will use complete cases where those columns matter.
- Dropped `lnum`, which is identical to `lfam`.
- Left `logc`, `fmde`, `linc` and `lpi` as supplied. Their documented formulas do not match the data on every arm (see `Data_Dictionary.md`), and they encode how the source authors handled the free-care and deductible plans.
- Ran assertions on the cleaned frame: 20,190 rows, non-negative spending, `coins` in {0, 25, 50, 95, 100}, `year` from 1 to 5, `child` equals `xage < 18`, and `binexp` equals `meddol > 0`.

The result is saved as `data/processed/rand_hie_clean.csv` with 20,190 rows and 44 columns. `outputs/figures/spending_distribution.png` and `outputs/tables/spending_by_arm.csv` come from the same notebook.

## What the later notebooks will do

**03, experiment design.** Define the arms from the data and check whether people in each arm look alike on age, sex, income, family size, site and baseline health. Report arm sizes, the plan-to-coinsurance map, and any imbalance. The file does not carry a family id, so clustering at the family level cannot be rebuilt exactly. Random assignment happened at the family level in the original study; this file alone cannot re-prove it, so the notebook checks covariate balance and says so.

**04, statistical analysis.** Compare spending and visits across arms with an appropriate test for skewed, zero-heavy outcomes, report confidence intervals and effect sizes, and fit adjusted models that account for repeated person-years. Nothing is called significant without an interval and a stated test.

**05, cohort and retention.** In this dataset retention means another study year for the same person, not a return visit to a clinic. Cohorts will be defined from study year and plan. Because enrollment ran for different lengths, retention rates have to be interpreted against the enrollment window rather than as patient loyalty.

**06 to 08, features and modelling.** The target is annual medical spending (`meddol`), and because of the zeros the model will probably need two parts: one for any spending and one for the amount. Features will be chosen to avoid the duplicated columns flagged in the data dictionary. The train/test split will be by `zper`, not by row, so a person cannot appear on both sides. Models will be compared with a simple baseline, with cross-validation and metrics that suit the distribution. A model is included only if it has a use in the pricing story.

**09, revenue impact.** The scenario work translates estimated spending changes into revenue implications for a clinic. Observed RAND HIE spending is not clinic revenue, and the conversion will state every assumption it uses. Scenarios are presented as projections.

## Reproducibility

The random seed is 42, library versions are saved in `outputs/metrics/environment_versions.csv`, and paths are built from the notebook location rather than typed as absolute paths. The raw CSV is never edited. Each notebook reads the saved output of the previous stage. Notebooks are run top to bottom in order.

## Documentation map

| File | Content | Status |
|---|---|---|
| `Dataset_Documentation.md` | Provenance, structure, arms, missingness, quirks | Written |
| `Data_Dictionary.md` | Every column, type, definition and check note | Written |
| `Project_Methodology.md` | This file | Written |
| `Experiment_Design.md` | Arm definitions, balance checks, design limits | Written |
| `Statistical_Analysis.md` | Tests, intervals, effect sizes, adjusted results | Written |
| `Cohort_Analysis.md` | Cohort definitions and follow-up results | Written |
| `Feature_Engineering.md` | Modelling table, targets, predictors, exclusions | Written |
| `Predictive_Modeling.md` | Models, holdout metrics, interpretation, caveats | Written |
| `Model_Evaluation.md` | Model choice, validation, metrics, limits | Written |
| `Revenue_Impact.md` | Scenario assumptions and projections | Written |
| `README.md` | Problem statement, solution, methodology, conclusion | Written |
| `Limitations.md` | Full list of limits collected across the project | Written |
| `Business_Recommendations.md` | Recommendations tied to findings | Written |

## Open points

- Decide how to handle the 4 to 5 rows with missing `educdec`, `mdeoff` and `pioff` when those columns enter a model.
- Pick the health index for modelling: `xghindx` is the only complete version.
- Check whether the two `meddol` rows that do not match their component sum matter for the main results.
- State the assumptions that carry RAND HIE findings across to an Ahmedabad clinic pricing decision. Those assumptions are the weakest link in the translation and belong in the final recommendations.
